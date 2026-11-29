// NIC Communication Protocol v1 - firmware referensi ESP32.
// Spesifikasi: docs/NCP-v1.md
//
// Controller membuat jaringan Wi-Fi sendiri (NIC-xxxx) dan juga mengiklankan layanan BLE.
// Aplikasi memakai:
//   - Wi-Fi: POST http://192.168.4.1/ncp/v1/message (port 80)
//   - BLE  : layanan 4e490001-..., RX write, TX notify
//
// USB serial: satu amplop JSON per baris, 115200 baud, diakhiri '\n'.
// Dependensi: arduino-esp32 2.0.17, ArduinoJson 6.21.5

#include <WiFi.h>
#include <WebServer.h>
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <ArduinoJson.h>
#include <string.h>
#include "config.h"

static const char* kServiceUuid = "4e490001-0000-4000-8000-00805f9b34fb";
static const char* kRxUuid      = "4e490002-0000-4000-8000-00805f9b34fb";
static const char* kTxUuid      = "4e490003-0000-4000-8000-00805f9b34fb";
static const size_t kMaxWrite   = 20;  // MTU 23 dikurangi 3 byte header ATT

WebServer server(80);
BLECharacteristic* txChar = nullptr;
String rxBuffer;

// ---------- Identitas ----------

String deviceId() {
  char buf[17];
  snprintf(buf, sizeof(buf), "%016llX", (unsigned long long)ESP.getEfuseMac());
  return String(buf);
}

void putIfSet(JsonObject obj, const char* key, const char* value) {
  if (value[0] != '\0') {
    obj[key] = value;
  }
}

void fillIdentity(JsonObject p) {
  putIfSet(p, "manufacturer", NCP_MANUFACTURER);
  putIfSet(p, "model", NCP_MODEL);
  putIfSet(p, "hardwareRevision", NCP_HW_REVISION);
  p["chipFamily"] = ESP.getChipModel();  // dibaca dari chip, bukan ditebak
  putIfSet(p, "firmwareVersion", NCP_FW_VERSION);
  p["protocolVersion"] = 1;
  p["deviceId"] = deviceId();
  JsonArray caps = p.createNestedArray("capabilities");
  caps.add("identify");
}

// ---------- Pemrosesan pesan NCP ----------

String errorEnvelope(int id, const char* code, const char* message) {
  DynamicJsonDocument res(256);
  res["v"] = 1;
  res["type"] = "ERROR";
  res["id"] = id;
  JsonObject p = res.createNestedObject("payload");
  p["code"] = code;
  p["message"] = message;
  String out;
  serializeJson(res, out);
  return out;
}

String handleMessage(const String& raw) {
  DynamicJsonDocument req(512);
  if (deserializeJson(req, raw)) {
    return errorEnvelope(0, "BAD_REQUEST", "JSON tidak valid");
  }
  int v = req["v"] | -1;
  int id = req["id"] | 0;
  const char* type = req["type"] | "";

  if (v != 1) {
    return errorEnvelope(id, "UNSUPPORTED_VERSION", "Hanya NCP v1 yang didukung");
  }

  DynamicJsonDocument res(1024);
  res["v"] = 1;
  res["id"] = id;

  if (strcmp(type, "HELLO") == 0) {
    res["type"] = "HELLO_ACK";
    JsonObject p = res.createNestedObject("payload");
    p["protocolVersion"] = 1;
    p.createNestedArray("capabilities").add("identify");
  } else if (strcmp(type, "IDENTIFY") == 0) {
    res["type"] = "IDENTIFY_RESULT";
    fillIdentity(res.createNestedObject("payload"));
  } else {
    return errorEnvelope(id, "UNKNOWN_TYPE", "Jenis pesan tidak dikenal");
  }

  String out;
  serializeJson(res, out);
  return out;
}

// ---------- Wi-Fi (HTTP) ----------

void handleHttp() {
  server.send(200, "application/json", handleMessage(server.arg("plain")));
}

// ---------- BLE (GATT) ----------

void sendNotify(const String& message) {
  const uint8_t* data = (const uint8_t*)message.c_str();
  size_t total = message.length();
  size_t offset = 0;
  do {
    size_t n = min(kMaxWrite - 1, total - offset);
    bool more = (offset + n) < total;
    uint8_t chunk[kMaxWrite];
    chunk[0] = more ? 1 : 0;
    memcpy(chunk + 1, data + offset, n);
    txChar->setValue(chunk, n + 1);
    txChar->notify();
    delay(10);
    offset += n;
  } while (offset < total);
}

class RxCallbacks : public BLECharacteristicCallbacks {
  void onWrite(BLECharacteristic* c) override {
    std::string v = c->getValue();
    if (v.empty()) {
      return;
    }
    bool more = v[0] == 1;
    rxBuffer += String(v.substr(1).c_str());
    if (more) {
      return;
    }
    String message = rxBuffer;
    rxBuffer = "";
    sendNotify(handleMessage(message));
  }
};

// ---------- Setup ----------

void setup() {
  Serial.begin(115200);

  String ssid = String("NIC-") + deviceId().substring(12);
  WiFi.mode(WIFI_AP);
  WiFi.softAP(ssid.c_str(), strlen(NCP_AP_PASSWORD) > 0 ? NCP_AP_PASSWORD : nullptr);
  server.on("/ncp/v1/message", HTTP_POST, handleHttp);
  server.begin();

  BLEDevice::init(ssid.c_str());
  BLEServer* bleServer = BLEDevice::createServer();
  BLEService* service = bleServer->createService(kServiceUuid);

  BLECharacteristic* rx = service->createCharacteristic(
      kRxUuid, BLECharacteristic::PROPERTY_WRITE | BLECharacteristic::PROPERTY_WRITE_NR);
  rx->setCallbacks(new RxCallbacks());

  txChar = service->createCharacteristic(kTxUuid, BLECharacteristic::PROPERTY_NOTIFY);
  txChar->addDescriptor(new BLE2902());

  service->start();
  BLEAdvertising* adv = BLEDevice::getAdvertising();
  adv->addServiceUUID(kServiceUuid);
  adv->start();

}

void loop() {
  server.handleClient();
  if (Serial.available()) {
    String line = Serial.readStringUntil('\n');
    line.trim();
    if (line.length() > 0) {
      Serial.println(handleMessage(line));
    }
  }
}
