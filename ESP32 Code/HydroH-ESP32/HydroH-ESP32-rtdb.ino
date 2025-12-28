// ESP32 RTDB sketch with pH + turbidity + LCD display
#include <WiFi.h>
#include <HTTPClient.h>
#include <Wire.h>
#include <LiquidCrystal_I2C.h>

// --- User config ---
const char* ssid = "TP-Link_19c2";
const char* password = "71199238";

// Realtime Database URL (replace <PROJECT> and region if needed)
// Example: https://hydroharvest-1bfd0-default-rtdb.firebaseio.com/sensors/current.json
const char* rtdbUrl = "https://hydroharvest-1bfd0-default-rtdb.firebaseio.com/sensors/current.json";

// Device secret must match the value in your deployed RTDB rules (development-only).
const char* deviceSecret = "HH2025";

// ---------------------- SENSORS & CALIBRATION ----------------------
#define PH_PIN 34           // ESP32 analog pin for pH
#define TURBIDITY_PIN 35    // Turbidity Sensor OUT
#define VREF 3.3            // ESP32 voltage reference
#define ADC_RESOLUTION 4095.0  // 12-bit ADC

// New calibrated values supplied by you
float voltageAtPH7 = 2.57;
float voltageAtPH4 = 3.20;

float turbidityPoorVoltage = 2.57;
float turbidityGoodVoltage = 3.20;

// ---------------------- LCD SETUP ----------------------
LiquidCrystal_I2C lcd(0x27, 16, 2); // I2C address 0x27, 16x2 LCD

void setup() {
  Serial.begin(115200);
  delay(1000);

  // Init LCD
  lcd.init();
  lcd.backlight();
  lcd.clear();
  lcd.setCursor(0,0);
  lcd.print("HydroHarvest");
  lcd.setCursor(0,1);
  lcd.print("Connecting WiFi");

  // Connect WiFi
  WiFi.begin(ssid, password);
  unsigned long start = millis();
  while (WiFi.status() != WL_CONNECTED && millis() - start < 20000) {
    delay(500);
    Serial.print('.');
  }
  Serial.println();
  if (WiFi.status() == WL_CONNECTED) {
    Serial.print("WiFi connected, IP: ");
    Serial.println(WiFi.localIP());
    lcd.clear();
    lcd.setCursor(0,0);
    lcd.print("WiFi connected");
    lcd.setCursor(0,1);
    lcd.print(WiFi.localIP());
  } else {
    Serial.println("WiFi not connected (timeout)");
    lcd.clear();
    lcd.setCursor(0,0);
    lcd.print("WiFi failed");
  }
}

// ---------------------- READ pH ----------------------
float readPH() {
  float sum = 0;
  for (int i = 0; i < 10; i++) {
    sum += analogRead(PH_PIN);
    delay(10);
  }
  float adcValue = sum / 10.0;
  float voltage = adcValue * (VREF / ADC_RESOLUTION);
  float slope = (7.0 - 4.0) / (voltageAtPH7 - voltageAtPH4);
  float pH = slope * (voltage - voltageAtPH7) + 7.0;
  if (pH < 0) pH = 0;
  if (pH > 14) pH = 14;
  return pH;
}

// ---------------------- READ TURBIDITY ----------------------
int readTurbidityPercent() {
  int raw = analogRead(TURBIDITY_PIN);
  float voltage = raw * (3.3 / 4095.0);
  int percent = (int)((voltage - turbidityPoorVoltage) * 100.0 /
                      (turbidityGoodVoltage - turbidityPoorVoltage));
  if (percent < 0) percent = 0;
  if (percent > 100) percent = 100;
  return percent;
}

String turbidityLabelFromPercent(int percent) {
  if (percent <= 80) return "Unsafe"; // follow your earlier logic
  return "Safe";
}

// ---------------------- POST TO RTDB ----------------------
void postToRTDB(float ph, int turbidityPercent, float water_level, bool water_full) {
  if (WiFi.status() != WL_CONNECTED) {
    Serial.println("WiFi not connected, skipping POST");
    return;
  }

  HTTPClient http;
  http.begin(rtdbUrl);
  http.addHeader("Content-Type", "application/json");

  String body = "{";
  body += "\"ph\":" + String(ph, 2) + ",";
  body += "\"turbidity\":" + String(turbidityPercent) + ",";
  body += "\"waterLevel\":" + String(water_level, 3) + ",";
  body += "\"waterFull\":" + String(water_full ? "true" : "false") + ",";
  body += "\"deviceSecret\":\"" + String(deviceSecret) + "\"";
  body += "}";

  int httpCode = http.PUT(body);
  if (httpCode > 0) {
    Serial.print("PUT code: ");
    Serial.println(httpCode);
    String resp = http.getString();
    Serial.print("Resp: ");
    Serial.println(resp);
  } else {
    Serial.print("PUT failed, error: ");
    Serial.println(http.errorToString(httpCode));
  }

  http.end();
}

// ---------------------- UTILITY ----------------------
String getPHLabel(float pHValue) {
  if (pHValue < 6.5 || pHValue > 7.5) return "Unsafe";
  else return "Safe";
}

void loop() {
  float ph = readPH();
  int turbidityPercent = readTurbidityPercent();
  String turbLabel = turbidityLabelFromPercent(turbidityPercent);
  String pHLabel = getPHLabel(ph);

  float water_level = 0.5; // Replace with real sensor if available
  bool water_full = (water_level >= 0.95);

  // Serial output
  Serial.print("Purity: ");
  Serial.print(turbidityPercent);
  Serial.print("% (");
  Serial.print(turbLabel);
  Serial.println(")");

  Serial.print("pH: ");
  Serial.print(ph, 2);
  Serial.print(" (");
  Serial.print(pHLabel);
  Serial.println(")");

  // LCD output (fit into 16x2)
  lcd.clear();
  lcd.setCursor(0,0);
  lcd.print("Pur:");
  lcd.print(turbidityPercent);
  lcd.print("% ");
  if (turbLabel == "Safe") lcd.print("OK"); else lcd.print("BAD");

  lcd.setCursor(0,1);
  lcd.print("pH:");
  lcd.print(ph, 2);
  lcd.print(" ");
  if (pHLabel == "Safe") lcd.print("OK"); else lcd.print("BAD");

  // Post to RTDB
  postToRTDB(ph, turbidityPercent, water_level, water_full);

  delay(1000);
}
