#include "WString.h"
#include "HardwareSerial.h"
#include "esp32-hal.h"
#include <sys/_types.h>
#pragma once

#include "wifi_config.hpp"
#include "sensor_humidade_temperatura.hpp"
#include "sensor_humidade_solo.hpp"
#include <Arduino.h>
#include <WebServer.h>
WebServer server(80);
WifiConfig wifi;


// HTML page template - What is displayed on browsers and respective actions
const char jsonSensorData[] PROGMEM = R"rawliteral(
    {
      "record": {
        "sensors": {
          "temperature": {
            "value": tv,
            "unit": "ºC"
          },
          "soil-humidity": {
            "value": shv,
            "unit": "%"
          },
          "humidity": {
            "value": hv,
            "unit": "%"
          }
        }
      }
    }

)rawliteral";

class SystemControlServer {
public:
  HTSensor htsensor;
  SHSensor shsensor;
  float soil_humidity;

  SystemControlServer() {}

  void begin() {
    wifi.begin();
    htsensor.begin();
    shsensor.begin();

    server.on("/get_latest_record", [this]() {
      this->send_latest_record();
    });

    server.on("/switchwifi", [this]() {
      this->switch_wifi();
    });

    server.on("/ipplease", [this]() {
      this->send_local_ip();
    });

    // Start the webserver
    server.begin();
    Serial.println("HTTP server started");
  }

  void handleClient() {
    wifi.update();
    server.handleClient();
    htsensor.update();
    shsensor.update();
  }

private:
  void send_latest_record() {
    String message = jsonSensorData;
    message.replace("tv", String(htsensor.temperature));
    message.replace("shv", String(shsensor.soil_humidity));
    message.replace("hv", String(htsensor.humidity));
    server.send(200, "text/plain", message);
  }

  // Function to handle the update of RGB values - http://192.168.4.1/setrgb
  // Function to handle the update of RGB values - http://192.168.4.1/switchwifi

  // Function to handle the update of RGB values - http://192.168.4.1/switchwifi?ssid=*&password=*
  void switch_wifi() {

    char new_ssid[64] = {};
    char new_password[64] = {};
    if (server.hasArg("ssid") && server.hasArg("password")) {
      Serial.printf("started new connection atempt\n");

      server.arg("ssid").toCharArray(new_ssid, sizeof(new_ssid));
      server.arg("password").toCharArray(new_password, sizeof(new_password));
      Serial.println(new_ssid);
      Serial.println(new_password);

      wifi.change_wifi(new_ssid, new_password);

      unsigned long start_time = millis();
      while (wifi.local_wifi_connected == false && millis() - start_time < 20000) {
        wifi.update();
      }


      Serial.printf("finished new connection atempt\n");
      server.send(200, "text/plain", wifi.local_ip.toString());
      return;
    }
    Serial.printf("finished new connection atempt\n");
    server.send(404, "text/plain", "nothing was done");
  }

  void send_local_ip() {
    server.send(200, "text/plain", wifi.local_ip.toString());
  }
};
