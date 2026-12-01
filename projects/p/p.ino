#include "config.h"

void setup() {
  Serial.begin(SERIAL_BAUD);
  pinMode(LED_PIN, OUTPUT);
  Serial.println("NIC SPEED TEST FIRMWARE");
}

void loop() {
  digitalWrite(LED_PIN, LOW);
  delay(BLINK_MS);
  digitalWrite(LED_PIN, HIGH);
  delay(BLINK_MS);
  Serial.println("tick");
}