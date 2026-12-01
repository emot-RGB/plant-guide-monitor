# Plant Guiding Monitor

A plant monitoring and guiding system that measures environmental conditions (temperature, air humidity, soil humidity) with an ESP32/Arduino setup and visualizes them live in a Godot desktop app, helping you keep plants (starting with mint) inside their healthy parameter ranges.

## Overview

- **Hardware side (`arduino_code`)**: C++ firmware for an ESP32 that reads sensors and publishes readings.
- **App side (`godot_code`)**: A Godot application (GDScript) that receives the sensor data and displays live graphs with visual value indicators.
- **Data contract (`json_format`)**: Shared JSON format used between the ESP32 and the Godot app.
- **Plant knowledge (`plant_parameters`)**: Ideal and critical parameter ranges per plant, with recommended actions.
- **3D design (`3D_project`)**: CAD model (`3d_monitor_structure.sc`) of the physical monitor structure.

## Repository Structure

```
plant-guide-monitor/
├── 3D_project/         # 3D model of the monitor structure
├── arduino_code/       # ESP32/Arduino firmware (plant/ and testing/)
├── godot_code/         # Godot monitoring app (plant-quiding-monitor/)
├── json_format/        # JSON data format shared between ESP32 and Godot
├── plant_parameters/   # Reference parameter tables per plant
└── README.md
```

## JSON Data Format

The ESP32 sends readings in a simple, extensible structure (see `json_format/info_format.json`):

```json
{
  "record": {
    "sensors": {
      "temperature": { "value": 0, "unit": "ºC" },
      "humidity": { "value": 0, "unit": "%" }
    }
  }
}
```

Each sensor is a `{ "value": ..., "unit": ... }` pair, so new sensors (e.g. soil humidity) can be added without changing the overall format.

## Plant Parameters (Mint)

Reference values from `plant_parameters/pm.md`:

| Parameter | Ideal Range | Critical (Alert) | Recommended Action |
| --- | --- | --- | --- |
| Temperature (°C) | 18–25 | < 10 or > 30 | Protect from strong sun in heat; intense cold kills the plant |
| Soil humidity (%) | 60–80 | < 50 (dry) or > 85 (waterlogged) | Water when below ~55%; stop watering above 80% |
| Air humidity (%) | 50–70 | < 40 or > 85 | Good to know, but nothing can be done about it |

## Getting Started

### Firmware (ESP32)

1. Open the sketch in `arduino_code/plant/` with the Arduino IDE (or PlatformIO).
2. Install the required libraries for your sensors (temperature, air humidity, soil moisture).
3. Configure Wi-Fi credentials and the endpoint/host used to publish readings.
4. Flash the ESP32 and verify readings on the serial monitor.

### Godot App

1. Install [Godot](https://godotengine.org/).
2. Open the project in `godot_code/plant-quiding-monitor/`.
3. Run the project: it connects to the ESP32 data stream and displays live graphs of temperature, air humidity, and soil humidity with visual value indicators.

## License

Distributed under the [Apache-2.0 License](LICENSE).
