 #include <Arduino.h>
#include <WiFi.h>
#include <PubSubClient.h>
#include <ESP32Servo.h>
#include <Wire.h>
#include <Adafruit_BME280.h>
#include <Firebase_ESP_Client.h>
#include "addons/TokenHelper.h"
#include <time.h>
#include <sys/time.h>
#include <string.h>
#include <esp_mac.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <BLEAdvertising.h>
#include <ArduinoJson.h>
#include <Preferences.h>
#include <HTTPClient.h>

#define SERVICE_UUID        "12345678-1234-1234-1234-123456789abc"
#define CHAR_DEVICE_ID_UUID "12345678-1234-1234-1234-123456789ab1"
#define CHAR_WIFI_UUID      "12345678-1234-1234-1234-123456789ab2"
#define CHAR_STATUS_UUID    "12345678-1234-1234-1234-123456789ab3"

char saved_ssid[64]     = "";
char saved_password[64] = "";
char deviceId[16]       = "";
/// Compte parent lie a la peluche (Firebase Auth UID, ~28 chars). Recu via BLE puis stocke en NVS.
/// Toutes les ecritures Firestore (`detections`, `alerts`, `devices`) sont taguees avec cette valeur
/// pour que l'app mobile filtre les donnees a l'utilisateur courant uniquement.
char linkedUid[40]      = "";
bool pairingDone        = false;
Preferences preferences;
const char* mqtt_server = "192.168.2.36";
const int   mqtt_port    = 1883;
const char* TOPIC_RESULT = "baby/audio/result";

char mqttClientId[28] = "esp32-peluche";

#define API_KEY    "AIzaSyDOyT7akbQSGbR4s0pnTl-owPLzALflQx8"
#define PROJECT_ID "safechild-app-59415"

FirebaseData   fbdo;
FirebaseAuth   auth;
FirebaseConfig config;

#define PIN_LED     2
#define PIN_SPOT_1  33
#define PIN_SPOT_2  13
#define SERVO1_PIN  25
#define SERVO2_PIN  26
#define MQ2_PIN     34
#define LDR_PIN     35

#define MQ2_SEUIL   2000
#define TEMP_MIN    14.0
#define TEMP_MAX    24.0
#define HUM_MIN     30.0
#define HUM_MAX     60.0
// Hysterese LDR : la pluche bascule en mode SOMBRE seulement si la valeur depasse LDR_SEUIL_DARK,
// et revient en CLAIR uniquement sous LDR_SEUIL_LIGHT. Entre les deux on garde l'etat precedent
// pour eviter le scintillement quand l'eclairage ambiant est juste au seuil.
#define LDR_SEUIL_DARK   550
#define LDR_SEUIL_LIGHT  420
// Compatibilite avec d'anciennes references (ex. log "LDR seuil") : seuil "central" indicatif.
#define LDR_SEUIL        500

WiFiClient      espClient;
PubSubClient    mqtt(espClient);
Servo           servo1;
Servo           servo2;
Adafruit_BME280 bme;

unsigned long last_mq2          = 0;
unsigned long last_bme          = 0;
unsigned long last_wifi_attempt = 0;
unsigned long last_firebase     = 0;
unsigned long last_cry_time     = 0;
unsigned long cry_start_time    = 0;
int           nb_cry_session    = 0;
int           cry_count         = 0;

/// Ne jamais appeler Firebase (TLS) depuis mqtt_callback — exécuter après mqtt.loop().
static struct {
  bool  hasWork;
  char  detType[16];
  long  detDuree;
  bool  doCryAlert;
  char  alertType[40];
  float at, ah, ap;
  int   ag;
  bool  doSensors;
} sMqttFirebasePending;

static void drainMqttFirebasePending() {
  if (!sMqttFirebasePending.hasWork) return;
  auto q = sMqttFirebasePending;
  memset(&sMqttFirebasePending, 0, sizeof(sMqttFirebasePending));

  send_detection(String(q.detType), q.detDuree);
  if (q.doCryAlert) send_alert(String(q.alertType), q.at, q.ah, q.ap, q.ag);
  if (q.doSensors) check_and_send_alerts();
}

#define INTERVAL_MQ2      (30UL * 60 * 1000)
#define INTERVAL_BME      (60UL * 60 * 1000)
#define INTERVAL_FIREBASE  (5UL * 60 * 1000)
#define INTERVAL_WIFI     5000
#define CRY_DEBOUNCE      3000

bool spots_cry           = false;
bool spots_ldr           = false;
bool spots_allumees      = false;
bool dernier_etat_sombre = false;
unsigned long dernier_changement_lumiere = 0;
// Plus le debounce est haut, moins on a de transitions parasites. 500 ms = invisible pour un humain
// mais filtre le bruit electrique + ombres passageres (main devant le capteur, etc.).
const unsigned long DEBOUNCE_DELAY = 500;

bool servo_actif      = false;
unsigned long servo_start     = 0;
unsigned long servo_last_move = 0;
bool servo_position   = false;

#define SERVO_DUREE    45000
#define SERVO_INTERVAL 300

// ══════════════════════════════════════════════════════════
//  BLE pairing (Wi‑Fi + deviceId), une seule fois — n’altère pas MQTT/Firebase existants
// ══════════════════════════════════════════════════════════

/// Identifiant stable sans Wi‑Fi (évite SC-0000 avant connexion STA).
String getDeviceId() {
  uint8_t mac[6];
  esp_read_mac(mac, ESP_MAC_WIFI_STA);
  char buf[16];
  snprintf(buf, sizeof(buf), "SC-%02X%02X", mac[4], mac[5]);
  return String(buf);
}

enum PairingState { BLE_ADVERTISING, BLE_RECEIVING, WIFI_CONNECTING, PAIRING_OK, PAIRING_FAIL };
PairingState pairingState = BLE_ADVERTISING;

BLEServer*         bleServer     = nullptr;
BLECharacteristic* charDeviceId  = nullptr;
BLECharacteristic* charWifi      = nullptr;
BLECharacteristic* charStatus    = nullptr;
unsigned long      wifiStartTime = 0;
bool               wifiAttempted = false;
bool               blePairingServiceInLoop = false;
unsigned long      bleDiscoveryWindowEnd = 0;
// 10 min : couvre largement le flow `Create account` -> formulaire -> intro pairing -> scan ->
// selection device -> Wi-Fi (verifie scan + saisie mdp). Ancienne valeur 3 min etait trop courte
// quand l'utilisateur prenait le temps de remplir le formulaire de signup.
static const unsigned long BLE_AUTO_WINDOW_MS = 600UL * 1000UL;

// True tant qu'un client GATT (l'app Flutter) est connecte a la peluche. Mis a jour par
// PairingServerCallbacks. Permet de geler toute action radio (heartbeat advertising, Firebase
// TLS) qui pourrait casser le lien GATT et provoquer GATT 239 UNKNOWN_GATT_ERROR cote app.
volatile bool g_bleClientConnected = false;

// True quand le pairing BLE est actif (advertising en cours OU client GATT connecte). On utilise
// ce signal pour mettre en pause Firebase TLS et eviter les conflits radio Wi-Fi/BLE qui sont
// la cause majeure des GATT 239 UNKNOWN_GATT_ERROR pendant le writeCharacteristic depuis l'app.
static inline bool ble_pairing_busy() {
  return blePairingServiceInLoop || g_bleClientConnected;
}

class PairingServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* s) override {
    g_bleClientConnected = true;
    Serial.println("BLE: client connecte (GATT)");
  }
  void onDisconnect(BLEServer* s) override {
    g_bleClientConnected = false;
    Serial.println("BLE: client deconnecte");
    // Relance auto l'advertising tant qu'on est en pairing actif (ex. utilisateur reessaye).
    if (pairingState == BLE_ADVERTISING || pairingState == PAIRING_FAIL) {
      delay(100);
      BLEDevice::getAdvertising()->start();
    }
  }
};

class WifiWriteCallback : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {
    String raw = pChar->getValue();
    if (raw.length() == 0) return;
    StaticJsonDocument<256> doc;
    DeserializationError err = deserializeJson(doc, raw.c_str());
    if (err) return;
    strlcpy(saved_ssid, doc["ssid"] | "", sizeof(saved_ssid));
    strlcpy(saved_password, doc["password"] | "", sizeof(saved_password));
    // L'app pousse l'UID Firebase du parent : il devient la cle de scope dans Firestore.
    // Chaque nouvelle connexion a un nouveau compte rebind la peluche au nouvel UID.
    const char* uidStr = doc["uid"] | "";
    if (uidStr && uidStr[0] != '\0') {
      strlcpy(linkedUid, uidStr, sizeof(linkedUid));
    }
    pairingState    = WIFI_CONNECTING;
    wifiAttempted   = false;
    Serial.println(String("BLE: credentials recus ssid=") + saved_ssid +
                   " uid=" + (linkedUid[0] ? linkedUid : "(non fourni)"));
  }
};

void startBLEAdvertising() {
  String devId = getDeviceId();
  strlcpy(deviceId, devId.c_str(), sizeof(deviceId));

  // Nom GAP fixe (aligné avec l’app : BlePairingScreen.pairingGapName). L’identifiant unique
  // reste exposé en lecture sur la caractéristique deviceId.
  BLEDevice::init("SafeChild-Pair");
  // MTU 247 (max ESP32) : le payload {ssid,password,uid} fait ~100 bytes. Avec MTU 23 par defaut
  // l'ecriture est fragmentee en 5+ paquets BLE et est plus exposee aux glitches radio.
  BLEDevice::setMTU(247);
  bleServer = BLEDevice::createServer();
  bleServer->setCallbacks(new PairingServerCallbacks());
  BLEService* svc = bleServer->createService(SERVICE_UUID);

  charDeviceId = svc->createCharacteristic(
      CHAR_DEVICE_ID_UUID, BLECharacteristic::PROPERTY_READ);
  charDeviceId->setValue(deviceId);

  charWifi = svc->createCharacteristic(
      CHAR_WIFI_UUID, BLECharacteristic::PROPERTY_WRITE);
  charWifi->setCallbacks(new WifiWriteCallback());

  charStatus = svc->createCharacteristic(
      CHAR_STATUS_UUID,
      BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY);
  charStatus->addDescriptor(new BLE2902());

  svc->start();
  BLEAdvertising* adv = BLEDevice::getAdvertising();
  adv->addServiceUUID(SERVICE_UUID);
  adv->setScanResponse(true);
  adv->setMinPreferred(0x06);
  adv->setMaxPreferred(0x12);
  {
    BLEAdvertisementData scanRsp;
    scanRsp.setName("SafeChild-Pair");
    adv->setScanResponseData(scanRsp);
  }
  adv->start();
  Serial.println(String("BLE: GAP=SafeChild-Pair, deviceId=") + devId);
}

// Efface NVS d'appairage puis redémarre (carte déjà appairée = plus de BLE visible).
static void factoryClearPairingAndRestart() {
  preferences.begin("pairing", false);
  preferences.clear();
  preferences.end();
  Serial.println("NVS pairing efface — redemarrage...");
  delay(400);
  ESP.restart();
}

static void pollSerialClearPairingCommand() {
  if (!Serial.available()) return;
  String cmd = Serial.readStringUntil('\n');
  cmd.trim();
  cmd.toLowerCase();
  if (cmd == "clear pairing" || cmd == "clearpairing") {
    factoryClearPairingAndRestart();
  }
}

static void bleEnterProvisioningMode(unsigned long windowMs) {
  if (bleServer == nullptr) {
    startBLEAdvertising();
  } else {
    String devId = getDeviceId();
    strlcpy(deviceId, devId.c_str(), sizeof(deviceId));
    if (charDeviceId) charDeviceId->setValue(deviceId);
    pairingState   = BLE_ADVERTISING;
    wifiAttempted  = false;
    BLEDevice::getAdvertising()->start();
    Serial.println(String("BLE: advertising repris, deviceId=") + devId);
  }
  blePairingServiceInLoop = true;
  bleDiscoveryWindowEnd   = (windowMs > 0) ? (millis() + windowMs) : 0;
  if (windowMs > 0) {
    Serial.println(String(">>> Bluetooth visible ") + (windowMs / 1000) +
                   "s pour l'app (Select a device).");
  } else {
    Serial.println(">>> Bluetooth visible (sans timeout). Scannez dans l'app.");
  }
}

static void bleStopDiscoveryWindow() {
  if (!blePairingServiceInLoop) return;
  if (pairingState != BLE_ADVERTISING) return;
  blePairingServiceInLoop = false;
  bleDiscoveryWindowEnd   = 0;
  BLEDevice::getAdvertising()->stop();
  Serial.println("BLE: fenetre decouverte terminee (commande ble pair pour relancer).");
}

void handlePairingLoop() {
  static unsigned long lastBlink = 0;
  static bool          ledState  = false;

  switch (pairingState) {
    case BLE_ADVERTISING:
      if (millis() - lastBlink > 300) {
        lastBlink = millis();
        ledState  = !ledState;
        digitalWrite(PIN_LED, ledState);
      }
      // Heartbeat 30 s : la couche radio ESP32 peut etre preemptee par Wi-Fi ou un crash mbedTLS,
      // ce qui tue silencieusement l'advertising BLE sans que pairingState change. start() est
      // idempotent : s'il est deja en cours, l'appel ne fait rien ; sinon il relance la diffusion.
      // CRITIQUE : on ne touche JAMAIS l'advertising tant qu'un client GATT est connecte, sinon
      // on casse le lien et l'app voit GATT 239 UNKNOWN_GATT_ERROR pendant le writeCharacteristic.
      {
        static unsigned long lastAdvHeartbeatMs = 0;
        if (!g_bleClientConnected && millis() - lastAdvHeartbeatMs > 30000UL) {
          lastAdvHeartbeatMs = millis();
          BLEDevice::getAdvertising()->start();
        }
      }
      break;

    case WIFI_CONNECTING:
      if (!wifiAttempted) {
        wifiAttempted   = true;
        wifiStartTime   = millis();
        // Casser proprement toute association residuelle (vers un ancien SSID NVS ou un
        // WiFi.begin() en cours dans gerer_wifi()) avant la nouvelle tentative. Sans ca,
        // esp_wifi_set_config rejette ("sta is connecting, cannot set config") et la
        // tentative de pairing timeout silencieusement a 15 s.
        WiFi.disconnect(true, false);
        delay(200);
        WiFi.mode(WIFI_STA);
        WiFi.begin(saved_ssid, saved_password);
        Serial.println(String("WiFi: tentative ") + saved_ssid);
      }
      if (WiFi.status() == WL_CONNECTED) {
        Serial.println(String("WiFi OK: ") + WiFi.localIP().toString());
        String okMsg = "OK:IP:" + WiFi.localIP().toString();
        charStatus->setValue(okMsg.c_str());
        charStatus->notify();
        preferences.begin("pairing", false);
        preferences.putString("ssid", saved_ssid);
        preferences.putString("password", saved_password);
        preferences.putString("deviceId", deviceId);
        // On persiste l'UID a chaque appairage reussi : un nouvel utilisateur qui rebind
        // la peluche ecrase l'ancien UID -> les nouvelles donnees Firestore lui sont taguees.
        preferences.putString("uid", linkedUid);
        preferences.putBool("done", true);
        preferences.end();
        pairingDone  = true;
        pairingState = PAIRING_OK;
        blePairingServiceInLoop = false;
        bleDiscoveryWindowEnd   = 0;
        BLEDevice::getAdvertising()->stop();
        digitalWrite(PIN_LED, HIGH);
        delay(2000);
        digitalWrite(PIN_LED, LOW);
      } else if (millis() - wifiStartTime > 15000) {
        Serial.println("WiFi FAIL: timeout");
        charStatus->setValue("FAIL");
        charStatus->notify();
        pairingState  = PAIRING_FAIL;
        wifiAttempted = false;
      }
      break;

    case PAIRING_FAIL:
      digitalWrite(PIN_LED, HIGH);
      delay(3000);
      digitalWrite(PIN_LED, LOW);
      WiFi.disconnect(true, true);
      BLEDevice::getAdvertising()->start();
      pairingState = BLE_ADVERTISING;
      break;

    case PAIRING_OK:
      break;

    default:
      break;
  }
}

// ══════════════════════════════════════════════════════════
//  Heure NTP lisible
// ══════════════════════════════════════════════════════════
String get_timestamp() {
  struct tm timeinfo;
  if (!getLocalTime(&timeinfo)) return "heure_inconnue";
  char timeStr[30];
  strftime(timeStr, sizeof(timeStr), "%Y-%m-%d %H:%M:%S", &timeinfo);
  return String(timeStr);
}

static bool clockIsValid() {
  time_t now = time(nullptr);
  return now > 1735689600; // 2025-01-01
}

static bool tryHttpTimeFallback() {
  if (WiFi.status() != WL_CONNECTED) return false;
  HTTPClient http;
  http.setTimeout(8000);
  if (!http.begin("http://worldtimeapi.org/api/timezone/Africa/Tunis")) return false;
  int code = http.GET();
  if (code != 200) {
    Serial.println(String("HTTP time: code=") + code);
    http.end();
    return false;
  }
  String body = http.getString();
  http.end();
  StaticJsonDocument<512> doc;
  if (deserializeJson(doc, body)) return false;
  long unixtime = doc["unixtime"].as<long>();
  if (unixtime <= 0) return false;
  // unixtime = epoch UTC (suffisant pour TLS / certificats).
  struct timeval tv;
  tv.tv_sec  = unixtime;
  tv.tv_usec = 0;
  settimeofday(&tv, nullptr);
  Serial.println(String("Heure (HTTP): ") + get_timestamp());
  return true;
}

static void tryClockSync() {
  if (clockIsValid()) return;
  if (WiFi.status() != WL_CONNECTED) return;
  static unsigned long nextAttempt = 0;
  if (millis() < nextAttempt) return;
  nextAttempt = millis() + 30000UL;
  struct tm tmCheck;
  if (getLocalTime(&tmCheck, 1500) && (tmCheck.tm_year + 1900) >= 2024) {
    Serial.println(String("NTP OK — ") + get_timestamp());
    return;
  }
  if (!tryHttpTimeFallback()) Serial.println("Heure: NTP+HTTP KO, retry 30s.");
}

// Flag file-scope (au lieu d'un static local) pour permettre a firestoreHandleResult() de
// forcer une re-initialisation complete (signUp + begin) apres N echecs SSL consecutifs.
bool g_firebaseStartedFlag = false;

static void tryFirebaseInit() {
  static bool giveUp          = false;
  static uint8_t signupTries  = 0;
  static unsigned long nextAttempt = 0;
  if (g_firebaseStartedFlag || giveUp) return;
  if (WiFi.status() != WL_CONNECTED) return;
  if (!clockIsValid()) {
    static unsigned long lastHint = 0;
    if (millis() - lastHint > 15000UL) {
      lastHint = millis();
      Serial.println("Firebase: en attente d'une horloge valide (NTP ou HTTP)...");
    }
    return;
  }
  if (millis() < nextAttempt) return;

  Serial.print("Firebase signUp anonyme...");
  if (!Firebase.signUp(&config, &auth, "", "")) {
    Serial.println(String(" ECHEC (") + config.signer.signupError.message.c_str() + ")");
    signupTries++;
    if (signupTries >= 3) {
      giveUp = true;
      Serial.println("Firebase: abandon apres 3 echecs — reboot pour reessayer.");
    } else {
      nextAttempt = millis() + 45000UL;
    }
    return;
  }
  Serial.println(" OK");
  Firebase.begin(&config, &auth);
  g_firebaseStartedFlag = true;
  Serial.println("Firebase begin() — token en arriere-plan.");
}

// Garde-fou heap : mbedtls_ssl_setup peut echouer silencieusement (Failed to initialize SSL
// layer) quand le heap est trop fragmente. 30 KB libres est le minimum qu'on a observe pour
// qu'un handshake TLS Firestore aboutisse de facon fiable sur ESP32.
static bool firebaseHeapOk(const char* tag) {
  uint32_t h = ESP.getFreeHeap();
  if (h < 30000UL) {
    Serial.printf("Firebase[%s]: heap trop bas (%u o), skip.\n", tag, h);
    return false;
  }
  return true;
}

// Compteur d'echecs SSL consecutifs : reset a 0 sur succes, incremente sur erreur SSL/network.
// Lu par loop() pour throttler le PERIODIC apres un fail (laisse mbedTLS respirer 1 cycle).
uint8_t kSslConsecutiveFailures = 0;

static bool firestoreErrAlreadyExists() {
  String e = fbdo.errorReason();
  e.toLowerCase();
  return e.indexOf("already_exists") >= 0 || e.indexOf("already exists") >= 0;
}

// Detecte un echec lie a la couche TLS / TCP (pas une vraie erreur metier Firestore).
// Sur ces erreurs on doit reset la session, pas relancer betement la meme requete.
static bool firestoreErrIsSslLike() {
  String e = fbdo.errorReason();
  e.toLowerCase();
  return e.indexOf("ssl") >= 0
      || e.indexOf("write error") >= 0
      || e.indexOf("connection") >= 0
      || e.indexOf("read timeout") >= 0;
}

// Handler centralise apres chaque appel Firestore :
//  - succes        : reset compteur, on est sain
//  - SSL/network   : clear() la session TLS, prochain appel reouvrira propre.
//                    apres 3 fails consecutifs, on force un re-init complet (signUp + begin).
static void firestoreHandleResult(bool ok) {
  if (ok) { kSslConsecutiveFailures = 0; return; }
  if (!firestoreErrIsSslLike()) return;
  kSslConsecutiveFailures++;
  Serial.printf("Firebase: SSL fail #%u -> reset session (%s)\n",
                kSslConsecutiveFailures, fbdo.errorReason().c_str());
  fbdo.clear();
  delay(500);
  yield();
  if (kSslConsecutiveFailures >= 3) {
    Serial.println("Firebase: 3 SSL fails -> full re-init prochain loop().");
    g_firebaseStartedFlag = false;
    kSslConsecutiveFailures = 0;
  }
}

static bool firestoreUpsertDeviceRow(const String& ts) {
  if (strlen(deviceId) == 0) return false;
  if (!firebaseHeapOk("devices")) return false;
  FirebaseJson devDoc;
  devDoc.set("fields/deviceId/stringValue", deviceId);
  devDoc.set("fields/online/booleanValue", true);
  devDoc.set("fields/lastSeen/stringValue", ts);
  // On replique le binding parent dans `devices/{id}` (champ aligne sur l'app : `userId`).
  // L'app filtre `devices` par `userId == currentUid` pour decider de l'UI.
  String mask = "deviceId,online,lastSeen";
  if (linkedUid[0] != '\0') {
    devDoc.set("fields/userId/stringValue", linkedUid);
    mask += ",userId";
  }
  bool createOk = Firebase.Firestore.createDocument(
      &fbdo, PROJECT_ID, "(default)", "devices", deviceId, devDoc.raw(), "");
  if (createOk) { firestoreHandleResult(true); return true; }
  if (firestoreErrAlreadyExists()) {
    delay(120);
    yield();
    String path = String("devices/") + deviceId;
    bool patchOk = Firebase.Firestore.patchDocument(
        &fbdo, PROJECT_ID, "(default)", path.c_str(), devDoc.raw(), mask.c_str());
    firestoreHandleResult(patchOk);
    return patchOk;
  }
  firestoreHandleResult(false);
  return false;
}

// ══════════════════════════════════════════════════════════
//  Calcul confort bébé — simple et correct
// ══════════════════════════════════════════════════════════
String calcul_confort(float temp, float humidite) {
  if (temp < TEMP_MIN)    return "TROP_FROID";
  if (temp > TEMP_MAX)    return "TROP_CHAUD";
  if (humidite < HUM_MIN) return "AIR_SEC";
  if (humidite > HUM_MAX) return "AIR_HUMIDE";
  return "IDEAL";
}

// ══════════════════════════════════════════════════════════
//  Projecteurs
// ══════════════════════════════════════════════════════════
void update_spots() {
  bool doit_allumer = spots_cry || spots_ldr;
  if (doit_allumer && !spots_allumees) {
    digitalWrite(PIN_SPOT_1, HIGH);
    digitalWrite(PIN_SPOT_2, HIGH);
    digitalWrite(PIN_LED,    HIGH);
    spots_allumees = true;
    Serial.println("💡 PROJECTEURS ALLUMES");
  } else if (!doit_allumer && spots_allumees) {
    digitalWrite(PIN_SPOT_1, LOW);
    digitalWrite(PIN_SPOT_2, LOW);
    digitalWrite(PIN_LED,    LOW);
    spots_allumees = false;
    Serial.println("🌙 PROJECTEURS ETEINTS");
  }
}

// ══════════════════════════════════════════════════════════
//  LDR — sombre = valeur haute, hysterese pour eviter le scintillement
// ══════════════════════════════════════════════════════════
void gerer_lumiere_ldr() {
  int  ldr_val = analogRead(LDR_PIN);

  // Hysterese : on ne change d'etat que si on franchit nettement le seuil OPPOSE.
  // Si on est CLAIR : on bascule en SOMBRE seulement si val > LDR_SEUIL_DARK (= bien sombre).
  // Si on est SOMBRE : on bascule en CLAIR seulement si val < LDR_SEUIL_LIGHT (= bien clair).
  // Sinon on reste dans l'etat actuel — la zone tampon [LIGHT..DARK] absorbe le bruit.
  bool nouvel_etat = dernier_etat_sombre;
  if (dernier_etat_sombre) {
    if (ldr_val < LDR_SEUIL_LIGHT) nouvel_etat = false;
  } else {
    if (ldr_val > LDR_SEUIL_DARK)  nouvel_etat = true;
  }

  if (nouvel_etat != dernier_etat_sombre) {
    if (millis() - dernier_changement_lumiere > DEBOUNCE_DELAY) {
      dernier_etat_sombre        = nouvel_etat;
      dernier_changement_lumiere = millis();
      if (nouvel_etat) {
        Serial.println("🌙 LDR: Sombre ! val=" + String(ldr_val));
        spots_ldr = true;
      } else {
        Serial.println("☀️ LDR: Clair ! val=" + String(ldr_val));
        spots_ldr = false;
      }
      update_spots();
    }
  }
}

// ══════════════════════════════════════════════════════════
//  Servos non bloquants
// ══════════════════════════════════════════════════════════
void servo_start_animation() {
  servo_actif     = true;
  servo_start     = millis();
  servo_last_move = millis();
  servo_position  = false;
  servo1.write(0);
  servo2.write(0);
  Serial.println("🎬 Servos démarrés");
}

void servo_stop_animation() {
  servo_actif = false;
  servo1.write(0);
  servo2.write(0);
  Serial.println("✅ Servos arrêtés");
}

void servo_update() {
  if (!servo_actif) return;
  if (millis() - servo_start >= SERVO_DUREE) {
    servo_stop_animation();
    return;
  }
  if (millis() - servo_last_move >= SERVO_INTERVAL) {
    servo_last_move = millis();
    servo_position  = !servo_position;
    servo1.write(servo_position ? 180 : 0);
    servo2.write(servo_position ? 180 : 0);
  }
}

// ══════════════════════════════════════════════════════════
//  Firebase — detections
// ══════════════════════════════════════════════════════════
void send_detection(String type, long duree_cry_sec) {
  static unsigned long lastDeviceUpsertMs = 0;

  if (!Firebase.ready()) { Serial.println("Firebase pas pret !"); return; }
  if (!firebaseHeapOk("detections")) return;
  yield();

  float  temp     = bme.readTemperature();
  float  humidite = bme.readHumidity();
  float  pression = bme.readPressure() / 100.0F;
  int    gaz      = analogRead(MQ2_PIN);
  int    ldr_val  = analogRead(LDR_PIN);
  String lumiere  = dernier_etat_sombre ? "SOMBRE" : "CLAIR";
  String confort  = calcul_confort(temp, humidite);
  String ts       = get_timestamp();

  FirebaseJson content;
  content.set("fields/type/stringValue",            type);
  content.set("fields/timestamp/stringValue",       ts);
  if (strlen(deviceId) > 0)
    content.set("fields/deviceId/stringValue", deviceId);
  // Scope par compte : l'app mobile lit `detections` filtree par `uid == currentUid`.
  if (linkedUid[0] != '\0')
    content.set("fields/uid/stringValue", linkedUid);
  content.set("fields/duree_cry_sec/integerValue",  String(duree_cry_sec));
  content.set("fields/nb_cry_session/integerValue", String(nb_cry_session));
  content.set("fields/cry_count/integerValue",      String(cry_count));
  content.set("fields/confort_bebe/stringValue",    confort);
  content.set("fields/temperature/doubleValue",     temp);
  content.set("fields/humidite/doubleValue",        humidite);
  content.set("fields/pression/doubleValue",        pression);
  content.set("fields/gaz/integerValue",            String(gaz));
  content.set("fields/lumiere/stringValue",         lumiere);
  content.set("fields/ldr_valeur/integerValue",     String(ldr_val));

  bool ok = Firebase.Firestore.createDocument(
    &fbdo, PROJECT_ID, "(default)", "detections", "", content.raw(), ""
  );
  firestoreHandleResult(ok);

  if (ok) {
    Serial.println(">>> [detections] OK: " + type +
                   " | " + ts +
                   " | duree=" + String(duree_cry_sec) + "s" +
                   " | confort=" + confort);
    // Deux requêtes HTTPS Firestore d'affilée sur le même FirebaseData font souvent planter
    // mbedTLS (Write Error: 0 / SSL init failed). Laisser lwIP / TLS se stabiliser.
    yield();
    delay(150);
    const unsigned long kDevUpsertMinIntervalMs = 8UL * 60UL * 1000UL;
    const bool doDeviceUpsert =
        (strlen(deviceId) > 0) &&
        (type != "PERIODIC" || (millis() - lastDeviceUpsertMs >= kDevUpsertMinIntervalMs));
    if (doDeviceUpsert) {
      if (!firestoreUpsertDeviceRow(ts)) {
        Serial.println(String("Device Firestore: ") + fbdo.errorReason());
      } else {
        lastDeviceUpsertMs = millis();
      }
    }
  } else {
    Serial.println(">>> [detections] ERREUR: " + fbdo.errorReason());
  }
}

// ══════════════════════════════════════════════════════════
//  Firebase — alerts
// ══════════════════════════════════════════════════════════
void send_alert(String alert_type, float temp, float humidite, float pression, int gaz) {
  if (!Firebase.ready()) { Serial.println("Firebase pas pret !"); return; }
  if (!firebaseHeapOk("alerts")) return;

  int    ldr_val = analogRead(LDR_PIN);
  String lumiere = dernier_etat_sombre ? "SOMBRE" : "CLAIR";
  String confort = calcul_confort(temp, humidite);
  String ts = get_timestamp();

  FirebaseJson content;
  content.set("fields/alert/stringValue",           alert_type);
  content.set("fields/timestamp/stringValue",       ts);
  if (strlen(deviceId) > 0)
    content.set("fields/deviceId/stringValue", deviceId);
  if (linkedUid[0] != '\0')
    content.set("fields/uid/stringValue", linkedUid);
  content.set("fields/confort_bebe/stringValue",    confort);
  content.set("fields/nb_cry_session/integerValue", String(nb_cry_session));
  content.set("fields/ldr_valeur/integerValue",     String(ldr_val));
  content.set("fields/temperature/doubleValue",     temp);
  content.set("fields/humidite/doubleValue",        humidite);
  content.set("fields/pression/doubleValue",        pression);
  content.set("fields/gaz/integerValue",            String(gaz));
  content.set("fields/lumiere/stringValue",         lumiere);

  bool ok = Firebase.Firestore.createDocument(
    &fbdo, PROJECT_ID, "(default)", "alerts", "", content.raw(), ""
  );
  firestoreHandleResult(ok);

  if (ok) {
    Serial.println(">>> [alerts] OK: " + alert_type +
                   " | " + ts +
                   " | confort=" + confort);
  } else {
    Serial.println(">>> [alerts] ERREUR: " + fbdo.errorReason());
  }
}

// ══════════════════════════════════════════════════════════
//  MQ2
// ══════════════════════════════════════════════════════════
void read_mq2() {
  int valeur = analogRead(MQ2_PIN);
  Serial.println("─────────────────────────────");
  Serial.print("  MQ2 valeur : "); Serial.println(valeur);
  if (valeur > MQ2_SEUIL) {
    Serial.println("  ⚠️  ALERTE GAZ DETECTE !");
    float temp     = bme.readTemperature();
    float humidite = bme.readHumidity();
    float pression = bme.readPressure() / 100.0F;
    send_alert("ALERT_GAZ", temp, humidite, pression, valeur);
  } else {
    Serial.println("  ✅  Air normal");
  }
  Serial.println("─────────────────────────────");
}

// ══════════════════════════════════════════════════════════
//  BME280
// ══════════════════════════════════════════════════════════
void read_bme() {
  float temp     = bme.readTemperature();
  float pression = bme.readPressure() / 100.0F;
  float humidite = bme.readHumidity();
  int   gaz      = analogRead(MQ2_PIN);

  Serial.println("═════════════════════════════");
  Serial.print("  Température : "); Serial.print(temp, 1);     Serial.println(" °C");
  Serial.print("  Pression    : "); Serial.print(pression, 1); Serial.println(" hPa");
  Serial.print("  Humidité    : "); Serial.print(humidite, 1); Serial.println(" %");
  Serial.print("  Confort bébé: "); Serial.println(calcul_confort(temp, humidite));

  if (temp < TEMP_MIN) {
    Serial.println("  🥶  ALERTE : Chambre trop FROIDE !");
    send_alert("ALERT_TEMP_FROID", temp, humidite, pression, gaz);
  } else if (temp > TEMP_MAX) {
    Serial.println("  🔥  ALERTE : Chambre trop CHAUDE !");
    send_alert("ALERT_TEMP_CHAUD", temp, humidite, pression, gaz);
  } else {
    Serial.println("  ✅  Température normale");
  }

  if (humidite < HUM_MIN) {
    Serial.println("  💧  ALERTE : Air trop SEC !");
    send_alert("ALERT_HUM_SEC", temp, humidite, pression, gaz);
  } else if (humidite > HUM_MAX) {
    Serial.println("  💦  ALERTE : Air trop HUMIDE !");
    send_alert("ALERT_HUM_HUMIDE", temp, humidite, pression, gaz);
  } else {
    Serial.println("  ✅  Humidité normale");
  }
  Serial.println("═════════════════════════════");
}

void check_and_send_alerts() {
  Serial.println("\n🔍 Vérification capteurs...");
  read_mq2();
  read_bme();
}

// ══════════════════════════════════════════════════════════
//  MQTT callback
// ══════════════════════════════════════════════════════════
void mqtt_callback(char* topic, byte* payload, unsigned int len) {
  String msg = "";
  for (unsigned int i = 0; i < len; i++) msg += (char)payload[i];
  msg.trim();
  Serial.println(">> MQTT recu: [" + msg + "]");

  if (msg == "CRY") {
    if (millis() - last_cry_time < CRY_DEBOUNCE) {
      Serial.println(">>> CRY doublon ignoré <<<");
      return;
    }
    last_cry_time = millis();
    cry_count++;
    nb_cry_session++;
    if (cry_count == 1) cry_start_time = millis();

    String niveau = (cry_count >= 2) ? "HIGH" : "MILD";
    spots_cry = true;
    update_spots();
    servo_start_animation();
    Serial.println("🍼 " + niveau + " (cry_count=" + String(cry_count) + ")");

    float t = bme.readTemperature();
    float h = bme.readHumidity();
    float p = bme.readPressure() / 100.0F;
    int   g = analogRead(MQ2_PIN);
    strncpy(sMqttFirebasePending.detType, niveau.c_str(),
            sizeof(sMqttFirebasePending.detType) - 1);
    sMqttFirebasePending.detType[sizeof(sMqttFirebasePending.detType) - 1] = '\0';
    sMqttFirebasePending.detDuree   = 0;
    sMqttFirebasePending.doCryAlert = true;
    snprintf(sMqttFirebasePending.alertType, sizeof(sMqttFirebasePending.alertType),
             "ALERT_CRY_%s", niveau.c_str());
    sMqttFirebasePending.at = t;
    sMqttFirebasePending.ah = h;
    sMqttFirebasePending.ap = p;
    sMqttFirebasePending.ag = g;
    sMqttFirebasePending.doSensors = true;
    sMqttFirebasePending.hasWork   = true;

  } else {
    long duree_cry = 0;
    if (cry_start_time > 0) {
      duree_cry      = (millis() - cry_start_time) / 1000;
      cry_start_time = 0;
    }

    String niveau;
    if      (cry_count == 0) niveau = "CALM";
    else if (cry_count == 1) niveau = "MILD";
    else                     niveau = "HIGH";

    Serial.println("⏱️ Durée: " + String(duree_cry) +
                   "s  Niveau: " + niveau);

    cry_count = 0;
    spots_cry = false;
    update_spots();
    servo_stop_animation();

    strncpy(sMqttFirebasePending.detType, niveau.c_str(),
            sizeof(sMqttFirebasePending.detType) - 1);
    sMqttFirebasePending.detType[sizeof(sMqttFirebasePending.detType) - 1] = '\0';
    sMqttFirebasePending.detDuree     = duree_cry;
    sMqttFirebasePending.doCryAlert  = false;
    sMqttFirebasePending.alertType[0] = '\0';
    sMqttFirebasePending.doSensors   = true;
    sMqttFirebasePending.hasWork     = true;
  }
}

// ══════════════════════════════════════════════════════════
//  Serial manuel
// ══════════════════════════════════════════════════════════
void handle_serial() {
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim(); cmd.toLowerCase();
    Serial.println(">> CMD: [" + cmd + "]");

    if (cmd == "cry") {
      cry_count++;
      nb_cry_session++;
      if (cry_count == 1) cry_start_time = millis();
      String niveau = (cry_count >= 2) ? "HIGH" : "MILD";
      spots_cry = true; update_spots(); servo_start_animation();
      send_detection(niveau, 0);
      float t = bme.readTemperature();
      float h = bme.readHumidity();
      float p = bme.readPressure() / 100.0F;
      int   g = analogRead(MQ2_PIN);
      send_alert("ALERT_CRY_" + niveau, t, h, p, g);
      check_and_send_alerts();
    }
    else if (cmd == "stop cry") {
      long duree = cry_start_time > 0 ? (millis() - cry_start_time) / 1000 : 0;
      String niveau = (cry_count == 0) ? "CALM" : (cry_count == 1) ? "MILD" : "HIGH";
      cry_count = 0; cry_start_time = 0;
      spots_cry = false; update_spots(); servo_stop_animation();
      send_detection(niveau, duree);
    }
    else if (cmd == "spots on")  { spots_cry = true;  update_spots(); }
    else if (cmd == "spots off") { spots_cry = false; update_spots(); }
    else if (cmd == "gaz")       { read_mq2(); }
    else if (cmd == "temp")      { read_bme(); }
    else if (cmd == "alert")     { check_and_send_alerts(); }
    else if (cmd == "reset") {
      nb_cry_session = 0; cry_count = 0;
      Serial.println("Compteurs remis à 0");
    }
    else if (cmd == "clear pairing" || cmd == "clearpairing") {
      factoryClearPairingAndRestart();
    }
    else if (cmd == "ble pair" || cmd == "blepair") {
      Serial.println("Mode appairage Bluetooth...");
      bleEnterProvisioningMode(0);
    }
    else if (cmd == "ldr") {
      int val = analogRead(LDR_PIN);
      Serial.println("LDR brut  : " + String(val));
      Serial.println("LDR seuil : " + String(LDR_SEUIL));
      Serial.println("LDR état  : " + String(val > LDR_SEUIL ? "SOMBRE" : "CLAIR"));
    }
    else if (cmd == "heure") {
      Serial.println("Heure : " + get_timestamp());
    }
    else if (cmd == "status") {
      Serial.println("=== STATUS ===");
      Serial.println("Heure             : " + get_timestamp());
      Serial.println("Nb pleurs session : " + String(nb_cry_session));
      Serial.println("CRY count         : " + String(cry_count));
      Serial.println("Spots allumés     : " + String(spots_allumees ? "OUI" : "NON"));
      Serial.println("Servos actifs     : " + String(servo_actif    ? "OUI" : "NON"));
      float t = bme.readTemperature();
      float h = bme.readHumidity();
      Serial.println("Temp              : " + String(t, 1) + " °C");
      Serial.println("Humidité          : " + String(h, 1) + " %");
      Serial.println("Confort bébé      : " + calcul_confort(t, h));
      int ldr = analogRead(LDR_PIN);
      Serial.println("LDR brut          : " + String(ldr));
      Serial.println("LDR état          : " + String(ldr > LDR_SEUIL ? "SOMBRE" : "CLAIR"));
      Serial.println("==============");
    }
    else {
      Serial.println(
          "Commandes: cry | stop cry | spots on/off | gaz | temp | ldr | heure | alert | reset | "
          "ble pair | clear pairing | status");
    }
  }
}

// ══════════════════════════════════════════════════════════
//  WiFi & MQTT
// ══════════════════════════════════════════════════════════

/// IP affichée / utilisée pour la dernière config PubSubClient (remplie par configureMqttHostForCurrentWiFi).
static char mqttTargetStr[48] = "";

/// Si l'ESP est sur le meme /24 que [mqtt_server], on utilise cette IP. Sinon (hotspot, autre LAN),
/// on utilise la passerelle WiFi — souvent le PC qui heberge Mosquitto en partage de connexion.
static void configureMqttHostForCurrentWiFi() {
  if (WiFi.status() != WL_CONNECTED) return;

  IPAddress esp = WiFi.localIP();
  IPAddress brk;
  if (!brk.fromString(mqtt_server)) {
    mqtt.setServer(mqtt_server, mqtt_port);
    strlcpy(mqttTargetStr, mqtt_server, sizeof(mqttTargetStr));
    return;
  }

  const bool sameSlash24 =
      (esp[0] == brk[0] && esp[1] == brk[1] && esp[2] == brk[2]);
  IPAddress gw = WiFi.gatewayIP();

  static IPAddress prevEsp;
  static uint8_t   prevMode = 255; // 0 = fixe, 1 = passerelle
  uint8_t mode = 0;
  if (sameSlash24) {
    mqtt.setServer(brk, mqtt_port);
    strlcpy(mqttTargetStr, mqtt_server, sizeof(mqttTargetStr));
    mode = 0;
  } else if (gw != IPAddress(0, 0, 0, 0)) {
    mqtt.setServer(gw, mqtt_port);
    strlcpy(mqttTargetStr, gw.toString().c_str(), sizeof(mqttTargetStr));
    mode = 1;
  } else {
    mqtt.setServer(brk, mqtt_port);
    strlcpy(mqttTargetStr, mqtt_server, sizeof(mqttTargetStr));
    mode = 0;
  }

  if (esp != prevEsp || mode != prevMode) {
    prevEsp  = esp;
    prevMode = mode;
    if (sameSlash24) {
      Serial.println(String("MQTT: broker ") + mqtt_server + " (meme sous-reseau que l'ESP).");
    } else if (gw != IPAddress(0, 0, 0, 0)) {
      Serial.println(
          String("MQTT: broker auto = passerelle ") + gw.toString() +
          " (l'ESP n'est pas sur le meme /24 que " + String(mqtt_server) +
          " — typique partage de connexion / hotspot).");
    }
  }
}

void gerer_wifi() {
  if (WiFi.status() == WL_CONNECTED) return;
  // Quand le pairing BLE essaie ses propres credentials (state WIFI_CONNECTING), c'est
  // handlePairingLoop() qui pilote WiFi.begin(). Si gerer_wifi() appelle aussi WiFi.begin()
  // toutes les 5 s, le driver renvoie "sta is connecting, cannot set config" et le pairing
  // timeout a 15 s -> "WiFi FAIL: timeout" cote app malgre des creds correctes.
  if (blePairingServiceInLoop && pairingState == WIFI_CONNECTING) return;
  if (mqtt.connected()) mqtt.disconnect();

  // ESP32 core 3.x : pas de WL_CONNECTING. Eviter un second WiFi.begin() pendant
  // l'association (erreur « sta is connecting, cannot set config »).
  static unsigned long wifiLastBeginMs = 0;
  const wl_status_t st = WiFi.status();
  const bool terminal =
      (st == WL_DISCONNECTED || st == WL_CONNECT_FAILED || st == WL_CONNECTION_LOST ||
       st == WL_NO_SSID_AVAIL || st == WL_STOPPED);
  const bool cooledDown = (millis() - wifiLastBeginMs > 12000UL);
  if (!terminal && !cooledDown) return;

  if (millis() - last_wifi_attempt >= INTERVAL_WIFI) {
    last_wifi_attempt = millis();
    wifiLastBeginMs   = millis();
    Serial.println("📡 Tentative connexion WiFi...");
    WiFi.mode(WIFI_STA);
    WiFi.begin(saved_ssid, saved_password);
  }
}

void connect_mqtt() {
  if (WiFi.status() != WL_CONNECTED) return;
  static unsigned long nextMqttAttemptMs = 0;
  static unsigned long lastMqttHelpMs   = 0;
  if (mqtt.connected()) return;
  if (millis() < nextMqttAttemptMs) return;

  configureMqttHostForCurrentWiFi();

  Serial.print("MQTT ");
  Serial.print(mqttTargetStr[0] ? mqttTargetStr : mqtt_server);
  Serial.print(':');
  Serial.print(mqtt_port);
  Serial.print(" ... ");

  if (mqtt.connect(mqttClientId)) {
    mqtt.subscribe(TOPIC_RESULT);
    Serial.println("OK");
    nextMqttAttemptMs = 0;
    lastMqttHelpMs   = millis();
    return;
  }

  const int st = mqtt.state();
  Serial.print("echec rc=");
  Serial.println(st);
  // rc=-2 (PubSubClient) = echec TCP vers le broker (port ferme, mauvaise IP, pare-feu, pas de route).
  nextMqttAttemptMs = millis() + 5000;

  if (st == -2 && (millis() - lastMqttHelpMs > 30000UL)) {
    lastMqttHelpMs = millis();
    IPAddress espIp  = WiFi.localIP();
    IPAddress brkIp;
    const bool brkParsed = brkIp.fromString(mqtt_server);
    const bool sameSlash24 =
        brkParsed && espIp[0] == brkIp[0] && espIp[1] == brkIp[1] && espIp[2] == brkIp[2];

    Serial.println("--- rc=-2 : TCP impossible vers le broker. Checklist ---");
    Serial.println(String("  1) Mosquitto ECOUTE sur ") + (mqttTargetStr[0] ? mqttTargetStr : mqtt_server) + ":" +
                   String(mqtt_port) + " (cible actuelle = ligne MQTT ci-dessus).");
    Serial.println(String("  2) IP de l'ESP: ") + espIp.toString());
    if (!sameSlash24 && brkParsed) {
      Serial.println(
          "  !! L'ESP n'est pas sur le meme /24 que mqtt_server — le firmware utilise la passerelle "
          "si possible (hotspot PC = souvent .137.1).");
    } else {
      Serial.println("  2b) Meme sous-reseau OK — verifier pare-feu / Mosquitto sur le PC.");
    }
    Serial.println("  3) Pare-feu Windows: regle entrant TCP " + String(mqtt_port) + " pour mosquitto.exe.");
    Serial.println(String("  4) PC: Test-NetConnection ") + (mqttTargetStr[0] ? mqttTargetStr : mqtt_server) +
                   " -Port " + String(mqtt_port));
  }
}

// ══════════════════════════════════════════════════════════
//  SETUP
// ══════════════════════════════════════════════════════════
void setup() {
  preferences.begin("pairing", true);
  pairingDone = preferences.getBool("done", false);
  if (pairingDone) {
    preferences.getString("ssid", saved_ssid, sizeof(saved_ssid));
    preferences.getString("password", saved_password, sizeof(saved_password));
    preferences.getString("deviceId", deviceId, sizeof(deviceId));
    preferences.getString("uid", linkedUid, sizeof(linkedUid));
    Serial.begin(115200);
    delay(300);
    Serial.println(String("Pairing existant: ") + deviceId +
                   " uid=" + (linkedUid[0] ? linkedUid : "(aucun)"));
    Serial.println(
        "Bluetooth: fenetre auto 3 min au boot, ou commande serial ble pair.");
  }
  preferences.end();

  if (!pairingDone) {
    Serial.begin(115200);
    delay(500);
    pinMode(PIN_LED, OUTPUT);
    digitalWrite(PIN_LED, LOW);
    Serial.println("1er boot: mode pairing BLE...");
    startBLEAdvertising();
    while (!pairingDone) {
      pollSerialClearPairingCommand();
      handlePairingLoop();
      delay(50);
    }
    Serial.println("Pairing OK ! Demarrage firmware...");
  }

  Serial.begin(115200);
  delay(1000);

  pinMode(PIN_LED,    OUTPUT);
  pinMode(PIN_SPOT_1, OUTPUT);
  pinMode(PIN_SPOT_2, OUTPUT);
  pinMode(MQ2_PIN,    INPUT);
  pinMode(LDR_PIN,    INPUT);

  servo1.attach(SERVO1_PIN);
  servo2.attach(SERVO2_PIN);
  servo1.write(0);
  servo2.write(0);

  digitalWrite(PIN_SPOT_1, LOW);
  digitalWrite(PIN_SPOT_2, LOW);
  digitalWrite(PIN_LED,    LOW);
  spots_allumees = false;

  Serial.println("Init BME280...");
  if (!bme.begin(0x76)) {
    Serial.println("❌ BME280 non detecte !");
  } else {
    bme.setSampling(
      Adafruit_BME280::MODE_NORMAL,
      Adafruit_BME280::SAMPLING_X2,
      Adafruit_BME280::SAMPLING_X16,
      Adafruit_BME280::SAMPLING_X1,
      Adafruit_BME280::FILTER_X16,
      Adafruit_BME280::STANDBY_MS_500
    );
    Serial.println("BME280 OK ✅");
  }

  Serial.println("\n=== ESP32 Peluche Bebe ===");

  // WiFi
  WiFi.begin(saved_ssid, saved_password);
  Serial.print("WiFi");
  while (WiFi.status() != WL_CONNECTED) { delay(500); Serial.print("."); }
  Serial.println("\nIP: " + WiFi.localIP().toString());
  WiFi.setSleep(false);
  // Hardening Wi-Fi : tx power max + auto-reconnect bas niveau pour eviter les drops brefs
  // qui coupent la session TLS pendant les appels Firestore (cause majeure de Write Error: 0).
  WiFi.setAutoReconnect(true);
  WiFi.setTxPower(WIFI_POWER_19_5dBm);
  delay(800);

  {
    uint8_t m[6];
    esp_read_mac(m, ESP_MAC_WIFI_STA);
    snprintf(mqttClientId, sizeof(mqttClientId), "esp32-peluche-%02X%02X", m[4], m[5]);
  }

  // NTP — Tunisie UTC+2 ; ne bloque pas le boot (UDP 123 souvent filtré).
  configTime(7200, 0, "pool.ntp.org", "time.google.com", "time.nist.gov");
  Serial.print("NTP (non-bloquant)");
  struct tm timeinfo;
  bool ntpOk = false;
  for (int i = 0; i < 10; i++) {
    if (getLocalTime(&timeinfo, 300)) {
      ntpOk = true;
      break;
    }
    Serial.print(".");
  }
  Serial.println();
  if (ntpOk) {
    Serial.println(String("Heure: ") + get_timestamp());
  } else {
    Serial.println("NTP boot KO — sync HTTP dans loop().");
  }

  config.api_key = API_KEY;
  config.token_status_callback = tokenStatusCallback;
  Firebase.reconnectWiFi(true);
  Firebase.reconnectNetwork(true);
  // Buffers mbedTLS reduits 1KB rx + 1KB tx (defaut 16KB chacun) : baisse drastique du heap
  // consomme par la session TLS et evite "Failed to initialize SSL layer" sur heap fragmente.
  fbdo.setBSSLBufferSize(1024, 1024);
  fbdo.setResponseSize(2048);
  // TCP keepalive : 5s idle, 5s interval, 1 probe -> tue les sockets zombies cote NAT/routeur
  // avant que le prochain appel Firestore ne renvoie "Write Error: 0".
  fbdo.keepAlive(5, 5, 1);
  Serial.println("Firebase: init asynchrone dans loop() (apres horloge valide).");

  // LDR état initial
  int ldr_init = analogRead(LDR_PIN);
  dernier_etat_sombre = (ldr_init > LDR_SEUIL);
  spots_ldr = dernier_etat_sombre;
  Serial.println("LDR initial: " + String(ldr_init) +
                 " → " + String(dernier_etat_sombre ? "SOMBRE" : "CLAIR"));
  update_spots();

  // MQTT
  mqtt.setBufferSize(4096);
  mqtt.setKeepAlive(60);
  mqtt.setSocketTimeout(20);
  configureMqttHostForCurrentWiFi();
  mqtt.setCallback(mqtt_callback);

  last_wifi_attempt = millis();
  last_mq2          = millis();
  last_bme          = millis();
  last_firebase     = millis();
  last_cry_time     = 0;
  cry_start_time    = 0;
  nb_cry_session    = 0;
  cry_count         = 0;

  Serial.println("\n✅ Systeme pret !\n");
  Serial.println(
      "Commandes: cry | stop cry | spots on/off | gaz | temp | ldr | heure | alert | reset | "
      "ble pair | clear pairing | status");

  bleEnterProvisioningMode(BLE_AUTO_WINDOW_MS);
}

// ══════════════════════════════════════════════════════════
//  LOOP
// ══════════════════════════════════════════════════════════
void loop() {
  if (blePairingServiceInLoop) {
    handlePairingLoop();
    if (bleDiscoveryWindowEnd != 0 &&
        (long)(millis() - bleDiscoveryWindowEnd) >= 0 &&
        pairingState == BLE_ADVERTISING) {
      bleStopDiscoveryWindow();
    }
  }

  tryClockSync();
  // Pendant le pairing BLE, on coupe toute activite Firebase TLS : c'est la cause majeure des
  // GATT 239 UNKNOWN_GATT_ERROR cote app (mbedTLS prend la radio pendant que BLE ecrit).
  if (!ble_pairing_busy()) tryFirebaseInit();
  static bool firebaseReadyAnnounced = false;
  if (!firebaseReadyAnnounced && !ble_pairing_busy() && Firebase.ready()) {
    firebaseReadyAnnounced = true;
    Serial.println("Firebase pret OK");
    Serial.println("\n📤 Vérification alertes initiales...");
    check_and_send_alerts();
  }

  gerer_lumiere_ldr();
  servo_update();

  if (WiFi.status() != WL_CONNECTED) gerer_wifi();
  if (WiFi.status() == WL_CONNECTED && !mqtt.connected()) connect_mqtt();
  mqtt.loop();
  // drainMqttFirebasePending() pousse a Firestore : on differe pendant le pairing pour ne pas
  // monopoliser la radio. Les flags MQTT restent en attente jusqu'au prochain tour de loop().
  if (!ble_pairing_busy()) drainMqttFirebasePending();
  handle_serial();

  if (millis() - last_mq2 >= INTERVAL_MQ2) { last_mq2 = millis(); read_mq2(); }
  if (millis() - last_bme >= INTERVAL_BME) { last_bme = millis(); read_bme(); }

  // PERIODIC : on saute aussi tant que kSslConsecutiveFailures > 0 pour laisser respirer
  // mbedTLS le temps que firestoreHandleResult() ait reset la session (sera remis a 0 soit
  // par un succes, soit par le full re-init au 3eme echec -> jamais bloque longtemps).
  if (!ble_pairing_busy() && kSslConsecutiveFailures == 0 &&
      millis() - last_firebase >= INTERVAL_FIREBASE) {
    last_firebase = millis();
    send_detection("PERIODIC", 0);
  }
}