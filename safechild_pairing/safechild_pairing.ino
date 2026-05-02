/*
 * Référence BLE / UUIDs alignés sur l’app Flutter (`BlePairingScreen`).
 * En production on ne flashe en général que :
 *   - hardware/2emeCartebabycry/2emeCartebabycry.ino
 *   - hardware/BabyCryGateway/BabyCryGateway.ino
 * Garde ce fichier pour tests Arduino isolés ou copie des constantes.
 */
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <WiFi.h>
#include <ArduinoJson.h>

static const char* SERVICE_UUID = "12345678-1234-1234-1234-123456789abc";
static const char* CHAR_DEVICE_ID_UUID = "12345678-1234-1234-1234-123456789ab1";
static const char* CHAR_WIFI_UUID = "12345678-1234-1234-1234-123456789ab2";
static const char* CHAR_STATUS_UUID = "12345678-1234-1234-1234-123456789ab3";
// Nom GAP fixe (même chaîne que `BlePairingScreen.pairingGapName` dans l’app Flutter).
static const char BLE_GAP_NAME[] = "SafeChild-Pair";

enum State { ADVERTISING, CONNECTING_WIFI, CONNECTED, FAILED };

// RGB LED pins (adjust to your board wiring)
static const uint8_t LED_PIN_R = 25;
static const uint8_t LED_PIN_G = 26;
static const uint8_t LED_PIN_B = 27;

static const uint32_t WIFI_TIMEOUT_MS = 15000;
static const uint32_t BLINK_SLOW_MS = 500;
static const uint32_t BLINK_FAST_MS = 100;
static const uint32_t STATUS_HOLD_MS = 3000;

BLEServer* pServer = nullptr;
BLEService* pService = nullptr;
BLEAdvertising* pAdvertising = nullptr;
BLECharacteristic* pDeviceIdCharacteristic = nullptr;
BLECharacteristic* pWifiCharacteristic = nullptr;
BLECharacteristic* pStatusCharacteristic = nullptr;

String deviceId;
String advertisingName;
String pendingSsid;
String pendingPassword;

State currentState = ADVERTISING;
bool wifiAttemptStarted = false;
bool wifiConnectedAnnounced = false;
bool ledOn = false;
uint32_t wifiStartMs = 0;
uint32_t stateEnteredMs = 0;
uint32_t blinkLastToggleMs = 0;

void setLed(bool r, bool g, bool b) {
  digitalWrite(LED_PIN_R, r ? HIGH : LOW);
  digitalWrite(LED_PIN_G, g ? HIGH : LOW);
  digitalWrite(LED_PIN_B, b ? HIGH : LOW);
}

void setState(State next) {
  currentState = next;
  stateEnteredMs = millis();
  blinkLastToggleMs = 0;
  ledOn = false;
}

void updateLedState() {
  const uint32_t now = millis();

  if (currentState == ADVERTISING) {
    if (now - blinkLastToggleMs >= BLINK_SLOW_MS) {
      blinkLastToggleMs = now;
      ledOn = !ledOn;
      setLed(false, false, ledOn);  // blue slow blink
    }
    return;
  }

  if (currentState == CONNECTING_WIFI) {
    if (now - blinkLastToggleMs >= BLINK_FAST_MS) {
      blinkLastToggleMs = now;
      ledOn = !ledOn;
      setLed(ledOn, ledOn, false);  // orange fast blink (red+green)
    }
    return;
  }

  if (currentState == CONNECTED) {
    setLed(false, true, false);  // green solid
    if (now - stateEnteredMs >= STATUS_HOLD_MS) {
      setLed(false, false, false);
    }
    return;
  }

  // FAILED
  setLed(true, false, false);  // red solid
  if (now - stateEnteredMs >= STATUS_HOLD_MS) {
    setLed(false, false, false);
    startBLEAdvertising();
    setState(ADVERTISING);
  }
}

String buildDeviceIdFromMac() {
  const String mac = WiFi.macAddress(); // "AA:BB:CC:DD:EE:FF"
  String hexOnly;
  hexOnly.reserve(12);
  for (size_t i = 0; i < mac.length(); i++) {
    if (mac[i] != ':') {
      hexOnly += mac[i];
    }
  }
  if (hexOnly.length() < 4) {
    return "SC-0000";
  }
  return "SC-" + hexOnly.substring(hexOnly.length() - 4);
}

void publishStatus(const String& status) {
  pStatusCharacteristic->setValue(status.c_str());
  pStatusCharacteristic->notify();
  Serial.printf("[STATUS] %s\n", status.c_str());
}

void startMqttFirebaseConnection() {
  // TODO: plug your existing MQTT/Firebase startup flow here.
  Serial.println("[MQTT] Starting normal MQTT/Firebase connection...");
}

void startBLEAdvertising() {
  if (pAdvertising == nullptr) return;
  pAdvertising->stop();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(true);
  pAdvertising->setMinPreferred(0x06);
  pAdvertising->setMinPreferred(0x12);
  pAdvertising->start();
  Serial.printf("[BLE] Advertising started as '%s'\n", advertisingName.c_str());
}

void beginWifiConnection(const String& ssid, const String& password) {
  pendingSsid = ssid;
  pendingPassword = password;
  wifiAttemptStarted = false;
  wifiConnectedAnnounced = false;
  setState(CONNECTING_WIFI);
}

void connectToWifi() {
  const uint32_t now = millis();

  if (!wifiAttemptStarted) {
    wifiAttemptStarted = true;
    wifiStartMs = now;
    WiFi.mode(WIFI_STA);
    WiFi.begin(pendingSsid.c_str(), pendingPassword.c_str());
    Serial.printf("[WIFI] Connecting to SSID '%s'\n", pendingSsid.c_str());
  }

  if (WiFi.status() == WL_CONNECTED) {
    if (!wifiConnectedAnnounced) {
      wifiConnectedAnnounced = true;
      const String okStatus = "OK:IP:" + WiFi.localIP().toString();
      publishStatus(okStatus);
      startMqttFirebaseConnection();
      setState(CONNECTED);
    }
    return;
  }

  if (now - wifiStartMs >= WIFI_TIMEOUT_MS) {
    Serial.println("[WIFI] Connection timeout");
    WiFi.disconnect(true, true);
    publishStatus("FAIL");
    setState(FAILED);
  }
}

class MyServerCallbacks : public BLEServerCallbacks {
  void onConnect(BLEServer* server) override {
    (void)server;
    Serial.println("[BLE] Client connected");
  }

  void onDisconnect(BLEServer* server) override {
    (void)server;
    Serial.println("[BLE] Client disconnected");
    if (currentState == ADVERTISING) {
      startBLEAdvertising();
    }
  }
};

class MyCharCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pCharacteristic) override {
    if (pCharacteristic->getUUID().toString() != String(CHAR_WIFI_UUID)) {
      return;
    }

    const std::string raw = pCharacteristic->getValue();
    if (raw.empty()) {
      Serial.println("[BLE] Empty WiFi payload");
      publishStatus("FAIL");
      setState(FAILED);
      return;
    }

    StaticJsonDocument<256> doc;
    const DeserializationError err = deserializeJson(doc, raw);
    if (err) {
      Serial.printf("[BLE] Invalid JSON: %s\n", err.c_str());
      publishStatus("FAIL");
      setState(FAILED);
      return;
    }

    const char* ssid = doc["ssid"] | "";
    const char* password = doc["password"] | "";

    if (strlen(ssid) == 0) {
      Serial.println("[BLE] Missing SSID in payload");
      publishStatus("FAIL");
      setState(FAILED);
      return;
    }

    Serial.printf("[BLE] Received WiFi credentials for '%s'\n", ssid);
    if (pAdvertising != nullptr) {
      pAdvertising->stop();
    }
    beginWifiConnection(String(ssid), String(password));
  }
};

void setup() {
  Serial.begin(115200);

  pinMode(LED_PIN_R, OUTPUT);
  pinMode(LED_PIN_G, OUTPUT);
  pinMode(LED_PIN_B, OUTPUT);
  setLed(false, false, false);

  deviceId = buildDeviceIdFromMac();
  advertisingName = BLE_GAP_NAME;
  Serial.printf("[BOOT] Device ID (caractéristique READ): %s | BLE visible: %s\n", deviceId.c_str(), advertisingName.c_str());

  BLEDevice::init(advertisingName.c_str());
  pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  pService = pServer->createService(SERVICE_UUID);

  pDeviceIdCharacteristic = pService->createCharacteristic(
    CHAR_DEVICE_ID_UUID,
    BLECharacteristic::PROPERTY_READ
  );
  pDeviceIdCharacteristic->setValue(deviceId.c_str());

  pWifiCharacteristic = pService->createCharacteristic(
    CHAR_WIFI_UUID,
    BLECharacteristic::PROPERTY_WRITE
  );
  pWifiCharacteristic->setCallbacks(new MyCharCallbacks());

  pStatusCharacteristic = pService->createCharacteristic(
    CHAR_STATUS_UUID,
    BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY
  );
  pStatusCharacteristic->addDescriptor(new BLE2902());
  pStatusCharacteristic->setValue("READY");

  pService->start();
  pAdvertising = BLEDevice::getAdvertising();
  startBLEAdvertising();
  setState(ADVERTISING);
}

void loop() {
  if (currentState == CONNECTING_WIFI) {
    connectToWifi();
  }

  updateLedState();
}
