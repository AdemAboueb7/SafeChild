#include <Arduino.h>
#include <WiFi.h>
#include <PubSubClient.h>
#include <SPI.h>
#include <SD.h>
#include "driver/i2s.h"
#include <string.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <BLEAdvertising.h>
#include <ArduinoJson.h>
#include <Preferences.h>
#include <esp_mac.h>

#define SERVICE_UUID        "12345678-1234-1234-1234-123456789abc"
#define CHAR_DEVICE_ID_UUID "12345678-1234-1234-1234-123456789ab1"
#define CHAR_WIFI_UUID      "12345678-1234-1234-1234-123456789ab2"
#define CHAR_STATUS_UUID    "12345678-1234-1234-1234-123456789ab3"

char saved_ssid[64]     = "";
char saved_password[64] = "";
char gw_device_id[16]  = "";
bool pairingDone        = false;
Preferences preferences;
const char* mqtt_server = "192.168.2.36";
const int   mqtt_port   = 1883;
const char* CLIENT_ID   = "esp32-baby-monitor";
const char* TOPIC_AUDIO  = "baby/audio/raw";
const char* TOPIC_RESULT = "baby/audio/result";

#define SD_CS   5
#define SD_SCK  18
#define SD_MOSI 23
#define SD_MISO 19
#define MIC_WS  15
#define MIC_SCK 14
#define MIC_SD  32
#define I2S_BCLK 26
#define I2S_LRC  25
#define I2S_DOUT 22
#define MIC_PORT I2S_NUM_0
#define SPK_PORT I2S_NUM_1
#define PIN_LED    2
#define BUTTON_PIN 13
#define SAMPLE_RATE   16000
#define RECORD_SECS   4
#define SAMPLES_TOTAL (SAMPLE_RATE * RECORD_SECS)
#define BYTES_TOTAL   (SAMPLES_TOTAL * 2)
#define CHUNK_SAMPLES 512

int16_t chunk_buf[CHUNK_SAMPLES];
int32_t tmp_buf[CHUNK_SAMPLES];
static uint8_t monoBuffer[2048];
static uint8_t stereoBuffer[4096];

volatile bool system_on     = false;
volatile bool cry_detected  = false;
volatile bool stop_playback = false;
volatile bool playing_music = false;
SemaphoreHandle_t stateMutex;

WiFiClient   espClient1;
PubSubClient mqttSend(espClient1);
WiFiClient   espClient2;
PubSubClient mqttRecv(espClient2);
SPIClass spi = SPIClass(VSPI);
bool spk_installed = false;
/// SD montee avec succes ? Si false, on continue (mode degrade : pas de WAV, mais MQTT audio OK).
bool sd_ready      = false;

/// Cible MQTT affichée (configureGatewayMqttHosts).
static char gwMqttTargetStr[48] = "";

/// Meme logique que la peluche : broker fixe si meme /24, sinon passerelle (hotspot Windows).
static void configureGatewayMqttHosts() {
  if (WiFi.status() != WL_CONNECTED) return;
  IPAddress esp = WiFi.localIP();
  IPAddress brk;
  if (!brk.fromString(mqtt_server)) {
    mqttSend.setServer(mqtt_server, mqtt_port);
    mqttRecv.setServer(mqtt_server, mqtt_port);
    strlcpy(gwMqttTargetStr, mqtt_server, sizeof(gwMqttTargetStr));
    return;
  }
  const bool same24 = (esp[0] == brk[0] && esp[1] == brk[1] && esp[2] == brk[2]);
  IPAddress gw = WiFi.gatewayIP();
  static IPAddress prevEsp;
  static uint8_t   prevMode = 255;
  uint8_t mode = 0;
  if (same24) {
    mqttSend.setServer(brk, mqtt_port);
    mqttRecv.setServer(brk, mqtt_port);
    strlcpy(gwMqttTargetStr, mqtt_server, sizeof(gwMqttTargetStr));
  } else if (gw != IPAddress(0, 0, 0, 0)) {
    mqttSend.setServer(gw, mqtt_port);
    mqttRecv.setServer(gw, mqtt_port);
    strlcpy(gwMqttTargetStr, gw.toString().c_str(), sizeof(gwMqttTargetStr));
    mode = 1;
  } else {
    mqttSend.setServer(brk, mqtt_port);
    mqttRecv.setServer(brk, mqtt_port);
    strlcpy(gwMqttTargetStr, mqtt_server, sizeof(gwMqttTargetStr));
  }
  if (esp != prevEsp || mode != prevMode) {
    prevEsp  = esp;
    prevMode = mode;
    if (same24) {
      Serial.println(String("MQTT: broker ") + mqtt_server + " (meme /24).");
    } else if (gw != IPAddress(0, 0, 0, 0)) {
      Serial.println(String("MQTT: broker auto = ") + gwMqttTargetStr + " (passerelle).");
    }
  }
}

// ══════════════════════════════════════════════════════════
//  BLE pairing Wi‑Fi uniquement (pas Firebase sur cette carte)
//  Même service / caractéristiques que 2emeCartebabycry + app Flutter.
// ══════════════════════════════════════════════════════════

static String gwBuildDeviceId() {
  uint8_t mac[6];
  esp_read_mac(mac, ESP_MAC_WIFI_STA);
  char buf[16];
  snprintf(buf, sizeof(buf), "SC-%02X%02X", mac[4], mac[5]);
  return String(buf);
}

enum GwPairingState { GW_ADVERTISING, GW_CONNECTING, GW_OK, GW_FAIL };
GwPairingState gwState          = GW_ADVERTISING;
BLECharacteristic* gwCharStatus = nullptr;
unsigned long      gwWifiStart  = 0;
bool                gwWifiAttempted = false;

class GwWifiCallback : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* pChar) override {
    String raw = pChar->getValue();
    if (raw.length() == 0) return;
    StaticJsonDocument<256> doc;
    DeserializationError err = deserializeJson(doc, raw.c_str());
    if (err) return;
    strlcpy(saved_ssid, doc["ssid"] | "", sizeof(saved_ssid));
    strlcpy(saved_password, doc["password"] | "", sizeof(saved_password));
    gwState           = GW_CONNECTING;
    gwWifiAttempted   = false;
    Serial.println(String("GW BLE: ssid=") + saved_ssid);
  }
};

void startGwBLE() {
  {
    const String id = gwBuildDeviceId();
    strlcpy(gw_device_id, id.c_str(), sizeof(gw_device_id));
  }
  BLEDevice::init("SafeChild-Pair");
  BLEServer* srv = BLEDevice::createServer();
  BLEService* svc = srv->createService(SERVICE_UUID);
  BLECharacteristic* did = svc->createCharacteristic(
      CHAR_DEVICE_ID_UUID, BLECharacteristic::PROPERTY_READ);
  did->setValue(gw_device_id);
  BLECharacteristic* cw = svc->createCharacteristic(
      CHAR_WIFI_UUID, BLECharacteristic::PROPERTY_WRITE);
  cw->setCallbacks(new GwWifiCallback());
  gwCharStatus = svc->createCharacteristic(
      CHAR_STATUS_UUID,
      BLECharacteristic::PROPERTY_READ | BLECharacteristic::PROPERTY_NOTIFY);
  gwCharStatus->addDescriptor(new BLE2902());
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
  Serial.println("GW BLE advertising...");
}

static void gwFactoryClearPairingAndRestart() {
  preferences.begin("gw_pairing", false);
  preferences.clear();
  preferences.end();
  Serial.println("GW: NVS pairing efface — redemarrage...");
  delay(400);
  ESP.restart();
}

static void gwPollSerialClearPairing() {
  if (!Serial.available()) return;
  String cmd = Serial.readStringUntil('\n');
  cmd.trim();
  cmd.toLowerCase();
  if (cmd == "clear pairing" || cmd == "clearpairing") {
    gwFactoryClearPairingAndRestart();
  }
}

void handleGwPairing() {
  static unsigned long lastBlink = 0;
  static bool          ledState  = false;
  switch (gwState) {
    case GW_ADVERTISING:
      if (millis() - lastBlink > 300) {
        lastBlink = millis();
        ledState  = !ledState;
        digitalWrite(PIN_LED, ledState);
      }
      break;
    case GW_CONNECTING:
      if (!gwWifiAttempted) {
        gwWifiAttempted = true;
        gwWifiStart     = millis();
        WiFi.mode(WIFI_STA);
        WiFi.begin(saved_ssid, saved_password);
      }
      if (WiFi.status() == WL_CONNECTED) {
        gwCharStatus->setValue("OK");
        gwCharStatus->notify();
        preferences.begin("gw_pairing", false);
        preferences.putString("ssid", saved_ssid);
        preferences.putString("password", saved_password);
        preferences.putString("deviceId", gw_device_id);
        preferences.putBool("done", true);
        preferences.end();
        pairingDone = true;
        gwState     = GW_OK;
        BLEDevice::getAdvertising()->stop();
        blink_led(3);
      } else if (millis() - gwWifiStart > 15000) {
        gwCharStatus->setValue("FAIL");
        gwCharStatus->notify();
        gwState           = GW_FAIL;
        gwWifiAttempted   = false;
      }
      break;
    case GW_FAIL:
      blink_led(5);
      WiFi.disconnect(true, true);
      BLEDevice::getAdvertising()->start();
      gwState = GW_ADVERTISING;
      break;
    case GW_OK:
      break;
  }
}

void blink_led(int times) {
  for (int i = 0; i < times; i++) {
    digitalWrite(PIN_LED, HIGH); delay(150);
    digitalWrite(PIN_LED, LOW);  delay(150);
  }
}

void mute_speaker_pins() {
  pinMode(I2S_BCLK, OUTPUT); digitalWrite(I2S_BCLK, LOW);
  pinMode(I2S_LRC,  OUTPUT); digitalWrite(I2S_LRC,  LOW);
  pinMode(I2S_DOUT, OUTPUT); digitalWrite(I2S_DOUT, LOW);
  Serial.println("OK: pins speaker silences");
}

void setup_mic_i2s() {
  i2s_config_t cfg = {
    .mode                 = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_RX),
    .sample_rate          = SAMPLE_RATE,
    .bits_per_sample      = I2S_BITS_PER_SAMPLE_32BIT,
    .channel_format       = I2S_CHANNEL_FMT_ONLY_LEFT,
    .communication_format = I2S_COMM_FORMAT_STAND_I2S,
    .intr_alloc_flags     = ESP_INTR_FLAG_LEVEL1,
    .dma_buf_count        = 4,
    .dma_buf_len          = 256,
    .use_apll             = false,
    .tx_desc_auto_clear   = false,
    .fixed_mclk           = 0
  };
  i2s_driver_install(MIC_PORT, &cfg, 0, NULL);
  i2s_pin_config_t pins = {
    .mck_io_num   = I2S_PIN_NO_CHANGE,
    .bck_io_num   = MIC_SCK,
    .ws_io_num    = MIC_WS,
    .data_out_num = I2S_PIN_NO_CHANGE,
    .data_in_num  = MIC_SD
  };
  i2s_set_pin(MIC_PORT, &pins);
  i2s_zero_dma_buffer(MIC_PORT);
  Serial.println("OK: MIC I2S pret");
}

void install_spk_i2s() {
  if (spk_installed) return;
  i2s_config_t config = {
    .mode                 = (i2s_mode_t)(I2S_MODE_MASTER | I2S_MODE_TX),
    .sample_rate          = 44100,
    .bits_per_sample      = I2S_BITS_PER_SAMPLE_16BIT,
    .channel_format       = I2S_CHANNEL_FMT_RIGHT_LEFT,
    .communication_format = I2S_COMM_FORMAT_STAND_I2S,
    .intr_alloc_flags     = ESP_INTR_FLAG_LEVEL1,
    .dma_buf_count        = 16,
    .dma_buf_len          = 512,
    .use_apll             = false,
    .tx_desc_auto_clear   = true,
    .fixed_mclk           = 0
  };
  i2s_pin_config_t pins = {
    .mck_io_num   = I2S_PIN_NO_CHANGE,
    .bck_io_num   = I2S_BCLK,
    .ws_io_num    = I2S_LRC,
    .data_out_num = I2S_DOUT,
    .data_in_num  = I2S_PIN_NO_CHANGE
  };
  i2s_driver_install(SPK_PORT, &config, 0, NULL);
  i2s_set_pin(SPK_PORT, &pins);
  i2s_zero_dma_buffer(SPK_PORT);
  spk_installed = true;
}

void uninstall_spk_i2s() {
  if (!spk_installed) return;
  i2s_driver_uninstall(SPK_PORT);
  spk_installed = false;
  mute_speaker_pins();
}

void play_wav(const char* path) {
  Serial.println(">>> SPEAKER DECLENCHE : " + String(path));
  if (!sd_ready) {
    Serial.println("SD non montee : lecture WAV ignoree (mode degrade).");
    return;
  }
  File audioFile = SD.open(path);
  if (!audioFile) { Serial.println("ERREUR: fichier introuvable !"); return; }
  audioFile.seek(44);
  install_spk_i2s();
  while (audioFile.position() < audioFile.size()) {
    bool must_stop = false;
    if (xSemaphoreTake(stateMutex, 0)) {
      must_stop = stop_playback;
      xSemaphoreGive(stateMutex);
    }
    if (must_stop) { Serial.println(">>> STOP recu <<<"); break; }
    int bytesRead = audioFile.read(monoBuffer, sizeof(monoBuffer));
    if (bytesRead <= 0) break;
    int stereoIdx = 0;
    for (int i = 0; i < bytesRead; i += 2) {
      stereoBuffer[stereoIdx++] = monoBuffer[i];
      stereoBuffer[stereoIdx++] = monoBuffer[i + 1];
      stereoBuffer[stereoIdx++] = monoBuffer[i];
      stereoBuffer[stereoIdx++] = monoBuffer[i + 1];
    }
    size_t bytesWritten;
    i2s_write(SPK_PORT, stereoBuffer, stereoIdx, &bytesWritten, portMAX_DELAY);
  }
  audioFile.close();
  uninstall_spk_i2s();
  Serial.println("Fin lecture WAV");
}

void mqtt_recv_callback(char* topic, byte* payload, unsigned int len) {
  String msg = "";
  for (unsigned int i = 0; i < len; i++) msg += (char)payload[i];
  msg.trim();
  Serial.println(">> RECU: [" + msg + "]");
  if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
    if (msg == "CRY") {
      cry_detected  = true;
      stop_playback = false;
      digitalWrite(PIN_LED, HIGH);
      Serial.println(">>> CRY FLAG = TRUE <<<");
    } else {
      cry_detected = false;
      if (playing_music) {
        stop_playback = true;
        Serial.println(">>> NO_CRY : STOP music <<<");
      } else {
        Serial.println(">>> NO_CRY : pas de stop <<<");
      }
      digitalWrite(PIN_LED, LOW);
    }
    xSemaphoreGive(stateMutex);
  }
}

void mqtt_recv_task(void* pvParameters) {
  mqttRecv.setCallback(mqtt_recv_callback);
  mqttRecv.setBufferSize(4096);
  mqttRecv.setKeepAlive(60);
  mqttRecv.setSocketTimeout(25);
  while (true) {
    if (WiFi.status() == WL_CONNECTED) configureGatewayMqttHosts();
    if (!mqttRecv.connected()) {
      Serial.println(String("[RECV] MQTT ") + (gwMqttTargetStr[0] ? gwMqttTargetStr : mqtt_server) + " ...");
      if (mqttRecv.connect("esp32-baby-recv")) {
        mqttRecv.subscribe(TOPIC_RESULT);
        Serial.println("[RECV] OK + abonne");
      } else {
        Serial.print("[RECV] echec rc=");
        Serial.println(mqttRecv.state());
        delay(3000);
        continue;
      }
    }
    mqttRecv.loop();
    delay(10);
  }
}

void connect_wifi() {
  if (saved_ssid[0] == '\0') {
    Serial.println(
        "WiFi: SSID vide — pas d'appairage dans NVS. Reflashez apres pairing BLE ou "
        "serial clear pairing puis refaire le pairing.");
    while (true) {
      delay(1000);
    }
  }
  WiFi.mode(WIFI_STA);
  WiFi.begin(saved_ssid, saved_password);
  Serial.print("WiFi connexion (SSID=");
  Serial.print(saved_ssid);
  Serial.println(") ...");
  unsigned long lastHint = millis();
  while (WiFi.status() != WL_CONNECTED) {
    delay(400);
    Serial.print(".");
    if (millis() - lastHint > 30000UL) {
      lastHint = millis();
      Serial.println(
          "\nWiFi: toujours pas connecte — mauvais mot de passe, routeur hors portee, "
          "ou WiFi 2.4 GHz requis. Le programme attend ici (boucle infinie tant que pas de WiFi).");
      Serial.print("WiFi (SSID=");
      Serial.print(saved_ssid);
      Serial.print(") ...");
    }
  }
  Serial.println("\nIP: " + WiFi.localIP().toString());
  WiFi.setSleep(false);
}

void connect_send_mqtt() {
  if (WiFi.status() != WL_CONNECTED) return;
  static unsigned long nextTry = 0;
  if (mqttSend.connected()) return;
  if (millis() < nextTry) return;
  configureGatewayMqttHosts();
  Serial.print(String("[SEND] MQTT ") + (gwMqttTargetStr[0] ? gwMqttTargetStr : mqtt_server) + " ...");
  if (mqttSend.connect("esp32-baby-send")) {
    Serial.println("OK");
    nextTry = 0;
    return;
  }
  Serial.print("echec rc=");
  Serial.println(mqttSend.state());
  nextTry = millis() + 4000;
}

void record_and_send() {
  if (!mqttSend.connected()) return;
  Serial.println("Enregistrement 4s...");
  if (!mqttSend.beginPublish(TOPIC_AUDIO, BYTES_TOTAL, false)) {
    Serial.println("beginPublish echoue (MQTT deconnecte ?)");
    return;
  }
  int chunks_total = SAMPLES_TOTAL / CHUNK_SAMPLES;
  for (int c = 0; c < chunks_total; c++) {
    size_t bytes_read = 0;
    i2s_read(MIC_PORT, tmp_buf, CHUNK_SAMPLES * sizeof(int32_t), &bytes_read, portMAX_DELAY);
    int got = bytes_read / sizeof(int32_t);
    for (int i = 0; i < got; i++) chunk_buf[i] = (int16_t)(tmp_buf[i] >> 16);
    mqttSend.write((uint8_t*)chunk_buf, got * 2);
    if (c % 10 == 0) { mqttSend.loop(); yield(); }
  }
  mqttSend.endPublish();
  Serial.println("Envoi termine");
}

void setup() {
  preferences.begin("gw_pairing", true);
  pairingDone = preferences.getBool("done", false);
  if (pairingDone) {
    preferences.getString("ssid", saved_ssid, sizeof(saved_ssid));
    preferences.getString("password", saved_password, sizeof(saved_password));
  }
  preferences.end();

  if (!pairingDone) {
    Serial.begin(115200);
    delay(500);
    pinMode(PIN_LED, OUTPUT);
    digitalWrite(PIN_LED, LOW);
    Serial.println("GW 1er boot: pairing BLE...");
    startGwBLE();
    while (!pairingDone) {
      gwPollSerialClearPairing();
      handleGwPairing();
      delay(50);
    }
    Serial.println("GW Pairing OK !");
  }

  Serial.begin(115200);
  delay(1000);
  pinMode(PIN_LED, OUTPUT);
  digitalWrite(PIN_LED, LOW);
  pinMode(BUTTON_PIN, INPUT_PULLUP);
  Serial.println("\n=== Baby Monitor ESP32 ===");
  Serial.println("RAM libre: " + String(ESP.getFreeHeap()) + " bytes");
  stateMutex = xSemaphoreCreateMutex();
  mute_speaker_pins();
  // Pull-up sur MISO : sans pull-up, beaucoup de cartes SD repondent en flottant et SD.begin echoue.
  pinMode(SD_MISO, INPUT_PULLUP);
  // CS HIGH par defaut : evite de ramener la carte en mode SPI avant le begin().
  pinMode(SD_CS, OUTPUT);
  digitalWrite(SD_CS, HIGH);
  spi.begin(SD_SCK, SD_MISO, SD_MOSI, SD_CS);

  // Retry SD.begin avec deux frequences (4 MHz puis 1 MHz). Beaucoup de modules SD bon marche
  // ou de cables longs/qualite douteuse exigent une frequence plus basse pour s'initialiser.
  const uint32_t kFreqs[] = { 4000000, 1000000 };
  for (uint8_t i = 0; i < sizeof(kFreqs) / sizeof(kFreqs[0]) && !sd_ready; i++) {
    for (uint8_t attempt = 0; attempt < 3 && !sd_ready; attempt++) {
      if (SD.begin(SD_CS, spi, kFreqs[i])) {
        sd_ready = true;
        Serial.println(String("OK: SD montee @ ") + (kFreqs[i] / 1000000) + " MHz");
        break;
      }
      Serial.println(String("SD.begin echoue (essai ") + (attempt + 1) +
                     " a " + (kFreqs[i] / 1000000) + " MHz)");
      delay(250);
    }
  }
  if (!sd_ready) {
    Serial.println("ECHEC SD ! Continue en mode degrade (pas de music.wav / bonjour.wav).");
    Serial.println("--- Checklist SD ---");
    Serial.println("  1) Carte inseree et formatee FAT32 (pas exFAT).");
    Serial.println("  2) Cablage : CS=GPIO5, SCK=18, MOSI=23, MISO=19 (verifier MOSI/MISO non inverses).");
    Serial.println("  3) Alim : module SD en 5V si possible, cable USB court/qualite.");
    Serial.println("  4) Contacts SD propres ; reduire la longueur des fils SPI.");
  } else {
    if (!SD.exists("/music.wav"))   Serial.println("ATTENTION: /music.wav absent !");
    else                            Serial.println("OK: /music.wav trouve");
    if (!SD.exists("/bonjour.wav")) Serial.println("ATTENTION: /bonjour.wav absent !");
    else                            Serial.println("OK: /bonjour.wav trouve");
  }
  setup_mic_i2s();
  connect_wifi();
  configureGatewayMqttHosts();
  mqttSend.setBufferSize(4096);
  mqttSend.setKeepAlive(60);
  mqttSend.setSocketTimeout(25);
  connect_send_mqtt();
  xTaskCreatePinnedToCore(mqtt_recv_task, "mqtt_recv", 8192, NULL, 1, NULL, 0);
  Serial.println("\nAttente bouton pour demarrer...\n");
}

void loop() {
  if (Serial.available()) {
    String cmd = Serial.readStringUntil('\n');
    cmd.trim();
    cmd.toLowerCase();
    if (cmd == "clear pairing" || cmd == "clearpairing") {
      gwFactoryClearPairingAndRestart();
    }
  }
  if (digitalRead(BUTTON_PIN) == LOW) {
    delay(50);
    if (digitalRead(BUTTON_PIN) == LOW) {
      while (digitalRead(BUTTON_PIN) == LOW) { delay(10); }
      if (!system_on) {
        system_on = true;
        blink_led(2);
        Serial.println(">>> SYSTEME ON <<<");
        if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
          stop_playback = false;
          cry_detected  = false;
          playing_music = false;
          xSemaphoreGive(stateMutex);
        }
        play_wav("/bonjour.wav");
      } else {
        system_on = false;
        digitalWrite(PIN_LED, LOW);
        Serial.println(">>> SYSTEME OFF <<<");
        if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
          stop_playback = true;
          cry_detected  = false;
          playing_music = false;
          xSemaphoreGive(stateMutex);
        }
      }
    }
  }

  if (!system_on) { delay(100); return; }

  connect_send_mqtt();
  mqttSend.loop();
  if (mqttSend.connected()) {
    record_and_send();
  } else {
    delay(200);
  }

  bool must_play = false;
  if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
    must_play    = cry_detected;
    cry_detected = false;
    xSemaphoreGive(stateMutex);
  }

  if (must_play) {
    Serial.println("=== LECTURE MUSIC.WAV ===");
    if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
      stop_playback = false;
      playing_music = true;
      xSemaphoreGive(stateMutex);
    }
    play_wav("/music.wav");
    if (xSemaphoreTake(stateMutex, portMAX_DELAY)) {
      playing_music = false;
      xSemaphoreGive(stateMutex);
    }
  }

  delay(100);
}