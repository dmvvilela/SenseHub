/*
  ESP32 SenseHub Sensor Example
  Connects to TLS-secured MQTT broker and sends sensor data
  
  Required Libraries:
  - PubSubClient
  - ArduinoJson
  - DHT sensor library (if using DHT22)
*/

#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <PubSubClient.h>
#include <ArduinoJson.h>
#include <DHT.h>

// WiFi credentials
const char* ssid = "YOUR_WIFI_SSID";
const char* password = "YOUR_WIFI_PASSWORD";

// MQTT settings
const char* mqtt_server = "YOUR_SERVER_IP";
const int mqtt_port = 8883;
const char* mqtt_user = "sensor";
const char* mqtt_password = "CHECK_OUTPUT_TXT_FILE";

// Device settings
const char* device_id = "esp32_01";
String data_topic = "sensors/" + String(device_id) + "/data";
String status_topic = "sensors/" + String(device_id) + "/status";

// Sensor pins
#define DHT_PIN 4
#define DHT_TYPE DHT22
DHT dht(DHT_PIN, DHT_TYPE);

// SSL Certificate (replace with your actual certificate)
const char* ca_cert = R"EOF(
-----BEGIN CERTIFICATE-----
[Your CA certificate content here - copy from certs/fullchain.pem]
-----END CERTIFICATE-----
)EOF";

WiFiClientSecure wifiClient;
PubSubClient mqttClient(wifiClient);

unsigned long lastMsg = 0;
int msgCount = 0;

void setup() {
  Serial.begin(115200);
  dht.begin();
  
  setup_wifi();
  
  // Configure SSL
  wifiClient.setCACert(ca_cert);
  // For testing with self-signed certificates, uncomment:
  // wifiClient.setInsecure();
  
  mqttClient.setServer(mqtt_server, mqtt_port);
  mqttClient.setCallback(callback);
}

void setup_wifi() {
  delay(10);
  Serial.println();
  Serial.print("Connecting to ");
  Serial.println(ssid);

  WiFi.begin(ssid, password);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("");
  Serial.println("WiFi connected");
  Serial.println("IP address: ");
  Serial.println(WiFi.localIP());
}

void callback(char* topic, byte* payload, unsigned int length) {
  Serial.print("Message arrived [");
  Serial.print(topic);
  Serial.print("] ");
  for (int i = 0; i < length; i++) {
    Serial.print((char)payload[i]);
  }
  Serial.println();
}

void reconnect() {
  while (!mqttClient.connected()) {
    Serial.print("Attempting MQTT connection...");
    
    if (mqttClient.connect(device_id, mqtt_user, mqtt_password)) {
      Serial.println("connected");
      
      // Send status message
      DynamicJsonDocument status(1024);
      status["device_id"] = device_id;
      status["status"] = "connected";
      status["timestamp"] = getTimestamp();
      status["ip"] = WiFi.localIP().toString();
      status["rssi"] = WiFi.RSSI();
      status["free_heap"] = ESP.getFreeHeap();
      status["uptime"] = millis() / 1000;
      status["short_message"] = "Device connected";
      status["level"] = 1;
      
      String statusStr;
      serializeJson(status, statusStr);
      mqttClient.publish(status_topic.c_str(), statusStr.c_str());
      
    } else {
      Serial.print("failed, rc=");
      Serial.print(mqttClient.state());
      Serial.println(" try again in 5 seconds");
      delay(5000);
    }
  }
}

void loop() {
  if (!mqttClient.connected()) {
    reconnect();
  }
  mqttClient.loop();

  unsigned long now = millis();
  if (now - lastMsg > 30000) { // Send data every 30 seconds
    lastMsg = now;
    
    // Read sensors
    float humidity = dht.readHumidity();
    float temperature = dht.readTemperature();
    
    if (isnan(humidity) || isnan(temperature)) {
      Serial.println("Failed to read from DHT sensor!");
      return;
    }

    // Create JSON payload
    DynamicJsonDocument doc(1024);
    doc["device_id"] = device_id;
    doc["timestamp"] = getTimestamp();
    doc["temperature"] = round(temperature * 100.0) / 100.0;
    doc["humidity"] = round(humidity * 100.0) / 100.0;
    doc["rssi"] = WiFi.RSSI();
    doc["uptime"] = millis() / 1000;
    doc["free_heap"] = ESP.getFreeHeap();
    doc["msg_count"] = ++msgCount;
    doc["short_message"] = "Sensor reading";
    doc["level"] = 1;
    doc["facility"] = "esp32-sensor";

    String message;
    serializeJson(doc, message);
    
    Serial.print("Publishing: ");
    Serial.println(message);
    
    if (mqttClient.publish(data_topic.c_str(), message.c_str())) {
      Serial.println("Message published successfully");
    } else {
      Serial.println("Failed to publish message");
    }
  }
}

String getTimestamp() {
  // Simple timestamp - in production use NTP
  return String(millis());
}
