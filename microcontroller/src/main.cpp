#include <BLEDevice.h>
#include <BLEUtils.h>
#include <BLEServer.h>
#include <IRremoteESP8266.h>
#include <IRsend.h>
#include <IRutils.h>

const uint16_t kIrLed = 4;
IRsend irsend(kIrLed);

#define SERVICE_UUID "4fafc201-1fb5-459e-8fcc-c5c9c331914b"
#define CHARACTERISTIC_UUID "beb5483e-36e1-4688-b7f5-ea07361b26a8"

struct IRCommand
{
  decode_type_t type;
  uint64_t code;
  uint16_t bits;
  bool pending = false;
} irCmd;

class MyServerCallbacks : public BLEServerCallbacks
{
  void onDisconnect(BLEServer *pServer)
  {
    delay(500);
    pServer->getAdvertising()->start();
  }
};

class MyCallbacks : public BLECharacteristicCallbacks
{
  void onWrite(BLECharacteristic *pCharacteristic)
  {
    std::string rxValue = pCharacteristic->getValue();
    if (rxValue.length() == 0)
      return;

    String data = String(rxValue.c_str());
    int firstComma = data.indexOf(',');
    int lastComma = data.lastIndexOf(',');

    if (firstComma == -1 || lastComma == -1 || firstComma == lastComma)
      return;

    String protocol = data.substring(0, firstComma);
    String hexStr = data.substring(firstComma + 1, lastComma);

    decode_type_t type = strToDecodeType(protocol.c_str());
    if (type == decode_type_t::UNKNOWN)
    {
      Serial.println("Unbekanntes Protokoll: " + protocol);
      return;
    }

    irCmd.type = type;
    irCmd.code = strtoull(hexStr.c_str(), NULL, 16);
    irCmd.bits = data.substring(lastComma + 1).toInt();
    irCmd.pending = true;
  }
};

void setup()
{
  Serial.begin(115200);
  irsend.begin();

  BLEDevice::init("ESP32_Universal_IR");
  BLEServer *pServer = BLEDevice::createServer();
  pServer->setCallbacks(new MyServerCallbacks());

  BLEService *pService = pServer->createService(SERVICE_UUID);
  BLECharacteristic *pChar = pService->createCharacteristic(
      CHARACTERISTIC_UUID,
      BLECharacteristic::PROPERTY_WRITE);
  pChar->setCallbacks(new MyCallbacks());

  pService->start();
  pServer->getAdvertising()->start();
  Serial.println("Bereit für Befehle via BLE...");
}

void loop()
{
  if (irCmd.pending)
  {
    irCmd.pending = false;
    for (int i = 0; i < 3; i++)
    {
      irsend.send(irCmd.type, irCmd.code, irCmd.bits);
      delay(40);
    }
    Serial.printf("Gesendet: %s 0x%llX (%d bits)\n",
                  typeToString(irCmd.type).c_str(), irCmd.code, irCmd.bits);
  }
}