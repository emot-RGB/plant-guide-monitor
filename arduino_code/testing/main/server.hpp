#include "WString.h"
#include "HardwareSerial.h"
#include "esp32-hal.h"
#pragma once

#include "wifi_config.hpp"
#include "sensor_humidade_temperatura.hpp"
#include "sensor_humidade_solo.hpp"
#include "relay.hpp"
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
<<<<<<< HEAD
=======
  Pump bomba;
  float soil_humidity;
>>>>>>> smaller-scope

  SystemControlServer() {}

  void begin() {
    wifi.begin();
    htsensor.begin();
    shsensor.begin();
    bomba.begin();

    server.on("/get_latest_record", [this]() {
      this->send_latest_record();
    });

    server.on("/switchwifi", [this]() {
      this->switch_wifi();
    });

    server.on("/ipplease", [this]() {
      this->send_local_ip();
    });

     server.on("/switchpumpstate", [this]() {
      this->switch_pump_state();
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
    //bomba.update(shsensor.soil_humidity);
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

    char new_ssid[21] = {};
    char new_password[21] = {};
    if (server.hasArg("ssid") && server.hasArg("password")) {
      Serial.printf("started new connection atempt\n");

      server.arg("ssid").toCharArray(new_ssid, sizeof(new_ssid));
      server.arg("password").toCharArray(new_password, sizeof(new_password));
      Serial.println(new_ssid);
      Serial.println(new_password);

      wifi.change_wifi(new_ssid, new_password);

      Serial.printf("finished new connection atempt\n");
      server.send(200, "text/plain", wifi.local_ip.toString()+String("\n")+String(wifi.local_ssid));
    }
  }

  void send_local_ip() {
    server.send(200, "text/plain", wifi.local_ip.toString()+String("\n")+String(wifi.local_ssid));
  }

  // Function to handle the update of RGB values - http://192.168.4.1/switchpumpstate?state=(1   /0    )
  //----------------------------------------------------------------------------------------(true/false)
  void switch_pump_state() {
    int new_state = NULL;
    if (server.hasArg("state")) {
      new_state = server.arg("state").toInt();

      (new_state==1)?bomba.ligar():bomba.desligar();
      
      Serial.printf("Pump state updated\n");
      server.send(200, "text/plain", String(bomba.is_on));
    }
  }

};
