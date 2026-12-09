#include "WString.h"
#include "server.hpp"
#include "IPAddress.h"
#pragma once

//#include "esp32-hal.h"
#include <Arduino.h>
#include <WiFi.h>
#include "../credencials.hpp"


const char* ssid = "ESP_Server";
const char* password = "12345678";





class WifiConfig {
public:
  String local_ssid;
  String local_password;
  IPAddress local_ip;

  bool local_wifi_connected;

  const char* host_ssid;
  const char* host_password;



  WifiConfig() {
  }

  void begin() {
    WiFi.mode(WIFI_MODE_APSTA);
    WiFi.softAP(ssid, password);

    Serial.println("\n\nesp32 host network");
    // Print the IP address of the server
    Serial.print("IP Address: ");
    Serial.println(WiFi.softAPIP());  //IP Address: 192.168.4.1

    WiFi.begin(ssidl, passwordl);

    // Print the IP address of the server
  }

  void change_wifi(const char new_ssid[64], const char new_password[64]) {
    local_ssid = new_ssid;
    local_password = new_password;
    WiFi.disconnect(true, true);
    
    local_wifi_connected = false;

    WiFi.mode(WIFI_MODE_APSTA);
    WiFi.begin(local_ssid, local_password);
    Serial.println("\n\nesp32 host network");
    // Print the IP address of the server
    Serial.print("IP Address: ");
    Serial.println(WiFi.softAPIP());  //IP Address: 192.168.4.1
    local_ip = WiFi.localIP();
  }



  void update() {
    static unsigned long time;
    if (local_wifi_connected) return;
    if (WiFi.status() != WL_CONNECTED && millis() - time > 10000) {
      Serial.println("no local network connected");
      time = millis();

    } else if (local_wifi_connected == false && WiFi.status() == WL_CONNECTED) {
      local_wifi_connected = true;
      Serial.println("\n\nLocal network Access Point Started");
      Serial.print("Local IP Address: ");
      Serial.println(WiFi.localIP());
      local_ip = WiFi.localIP();
    }
  }
};
