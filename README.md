# GPO 746 Rotary AI Voice Satellite (`GPO_AI`)

<img width="300" height="400" alt="GPO" src="https://github.com/user-attachments/assets/216dd074-17ee-4ca5-9ddf-b5ed886d7a1f" />

[![ESPHome](https://img.shields.io/badge/ESPHome-ESP32--S3-blue?logo=esphome)](https://esphome.io/)
[![Home Assistant](https://img.shields.io/badge/Home%20Assistant-Assist%20Satellite-41BDF5?logo=homeassistant)](https://www.home-assistant.io/)
[![Hardware](https://img.shields.io/badge/Hardware-GPO%20746%20(1970s)-orange)](#hardware--bill-of-materials)

A vintage **1970s GPO 746 rotary telephone** converted into a fully local **Home Assistant Assist voice satellite**. Built around an **ESP32-S3-DevKitC-1**, dedicated external **I2S audio DAC/amplifier**, dedicated external **I2S microphone ADC/preamp**, and a **`12V`-boosted TB6612FNG dual H-bridge** driving the original twin-gong magneto bell.

---

## Features

* **Authentic 1980s UK Exchange Experience**
  * **350 Hz UK Dial Tone:** Continuous `F4` (`349.2 Hz`) dial tone generated on handset lift until dialling begins.
  * **Mechanical Rotary Pulse Dialling:** Reads both the off-normal shunt contact (`GPIO39`) and pulse contact (`GPIO38`) with a uniform `2.2s` multi-digit buffer (`1`–`0`, up to 11 digits).
  * **Real Twin-Gong Mechanical Bell (`12V` Boosted):** Authentic UK double-ring cadence (`ring-ring ... ring-ring`) driven at `12V` via a step-up boost converter and `TB6612FNG` H-bridge into parallel-wired ringer coils.
  * **Instant Interrupts:** Spinning the dial or hanging up mid-sentence immediately cuts TTS audio, stops the media stream, and closes any open voice pipeline session.
* **Quick AI Connect (Double Hook-Flash)**
  * Briefly tap the cradle hook switch (`80ms–1200ms`) after lifting the handset to bypass dialling and open a direct conversation with your local AI assistant.
* **Briefing Script Response Keys (`2`–`5`)
When dialing `2`–`5` (or `142`), `homeassistant/automations/gpo_rotary_speed_dial.yaml` calls three scripts and expects specific response keys:
  * `2` / `142` (`gpo_phone_weather_briefing`) -> returns `weather_summary`
  * `3` (`get_energy_and_predbat_briefing`) -> returns `spoken_summary`
  * `4` (`get_house_and_car_status`) -> returns `spoken_heating_summary`
  * `5` (`get_house_and_car_status`) -> returns `spoken_car_and_ups_summary`
* **Rotary Speed Dial & Exchange Services (Home Assistant)**
  * `0` — Spoken Speed Dial Menu
  * `1` / `100` — Exchange Operator handoff directly into your AI assistant
  * `2`–`5` — Custom Home Assistant spoken briefings (weather, solar/battery energy, heating, car & UPS status)
  * `123` — Looping 1980s UK Speaking Clock (*"At the third stroke..."*) with `800 Hz` pips
  * `151` / `160` / `17070` — Exchange & BT line test desk checks
  * `192` — Directory Enquiries
  * `141` — Number withheld / stealth mode
  * `111` — Non-urgent household triage line
  * `180` & `888` — Rotating British & BT Dial-a-Joke lines
  * `746` — Secret Intelligence easter egg
  * `404` / `666` / `0898` / `000` / `222` — Classic exchange & switchroom easter eggs
  * `999` / `112` / `911` — Emergency service parodies (with rotating European accents on `112`)
* **Two-Way Call-Back & Notifications**
  * Trigger incoming bell rings from Home Assistant automations; lifting the handset answers the call and opens a live voice session.
- **3D-Printed Internal Mounting & Strain Relief (`hardware/openscad/`):**
  - Parametric OpenSCAD electronics sled (`gpo746_electronics_sled.scad`) with snap-fit pockets for the ESP32-S3-DevKitC-1, TB6612FNG, `12V` boost converter, and external I2S audio modules, plus tie-down bridges for the `VM` decoupling capacitor.
  - Parametric rear grommet strain-relief plug (`gpo746_usb_cable_keep.scad`) keyed to the GPO 746 line-cord notch with a pocket for the USB Type-C 6-pin breakout PCB.
    
---

## Hardware & Bill of Materials

| Component | Specification / Role |
| :--- | :--- |
| **Telephone Chassis** | Vintage **GPO 746** rotary telephone (retaining cradle hook switch, rotary dial, earpiece capsule, and twin-coil bell) |
| **Microcontroller** | **ESP32-S3-DevKitC-1** (`16MB` Flash, Octal PSRAM, ESP-IDF framework) |
| **Power Entry** | **USB Type-C Female 6-Pin `2.54mm` Breakout PCB** mounted cleanly at the rear cord grommet (`5V` `VBUS` & `GND`) |
| **Ringer Boost & Decoupling** | **Mini DC Step-Up Boost Converter (`5V → 12V`)** + **Bulk Electrolytic Decoupling Capacitor (`16V–25V` rated)** across the `12V` `VM` rail and `GND` |
| **Ringer Bell Driver** | **TB6612FNG Dual H-Bridge Motor Driver** (`12V` `VM` supply) driving the two GPO 746 bell coils re-wired **in parallel** (`~250 Ω` combined) with the legacy bell capacitor removed |
| **Speaker / Earpiece Path** | External **I2S DAC + Mono Amplifier** (e.g., MAX98357A) driving the original GPO 746 earpiece capsule over two dedicated cores of the handset cord |
| **Microphone Path** | External **I2S Audio ADC + Electret Mic Preamp** (e.g., PCM1808 I2S ADC with `MCLK` + preamp) wired over the other two isolated cores of the handset cord to a replacement electret capsule in the mouthpiece |

---

## GPIO Pinout Summary

Defined in [`esphome/telephone.yaml`](esphome/telephone.yaml):

| Subsystem | Signal | ESP32-S3 GPIO | Configuration / Notes |
| :--- | :--- | :--- | :--- |
| **Hook Switch** | Handset Off-Hook | `GPIO4` | `INPUT_PULLUP`, `inverted: true` (switches to `GND`) |
| **Rotary Dial** | Off-Normal (Shunt) | `GPIO39` | `INPUT_PULLUP`, `inverted: true` (`ON` while wheel turns) |
| **Rotary Dial** | Pulse Contact | `GPIO38` | `INPUT_PULLUP`, `inverted: false` (counts pulses while `GPIO39` is `ON`) |
| **I2S Speaker Out** | `DOUT` / `BCLK` / `LRCLK` | `GPIO11` / `GPIO12` / `GPIO13` | External I2S DAC/amp to handset earpiece |
| **I2S Mic In** | `DIN` / `BCLK` / `LRCLK` / `MCLK` | `GPIO1` / `GPIO10` / `GPIO14` / `GPIO2` | External I2S ADC + mic preamp from handset mouthpiece |
| **Ringer H-Bridge** | `AIN1` / `AIN2` (`TB6612FNG`) | `GPIO6` / `GPIO7` | `STBY` & `PWMA` tied to `3V3`, `VM` to `12V` boost output, `AO1`/`AO2` to parallel bell coils |

---

## Repository Structure

```text
GPO_AI/
├── README.md
├── .gitignore
├── docs/
│   └── BUILD_GUIDE.md
├── esphome/
│   ├── telephone.yaml
│   └── secrets.example.yaml
├── hardware/
│   └── openscad/
│       ├── gpo746_electronics_sled.scad
│       └── gpo746_usb_cable_keep.scad
└── homeassistant/
    ├── automations/
    │   ├── gpo_rotary_speed_dial.yaml
    │   └── gpo_abort_speech.yaml
    └── scripts/
        └── gpo_phone_callbacks_example.yaml
```

---

## Quick Start

1. **Hardware Teardown & Wiring:** Strip the legacy PSTN induction coil, legacy bell capacitor, and dial spark-quench network; re-strap the bell coils in parallel for `12V` boosted H-bridge drive; and split the 4-core handset cord into isolated earpiece and electret mic preamp pairs. Follow [`docs/BUILD_GUIDE.md`](docs/BUILD_GUIDE.md) step by step.
2. **Flash ESPHome:**
   * Copy `esphome/secrets.example.yaml` to `esphome/secrets.yaml` and add your Wi-Fi credentials and API encryption key.
   * Flash `esphome/telephone.yaml` to your **ESP32-S3-DevKitC-1** via USB-C (subsequent updates work via OTA).
3. **Configure Home Assistant:**
   * Adopt **GPO Voice Satellite** in **Settings → Devices & Services → ESPHome** and assign your Assist pipeline (e.g., Faster-Whisper STT + local LLM + Piper TTS `en_GB-alba-medium`).
   * Import `homeassistant/automations/gpo_rotary_speed_dial.yaml` and `homeassistant/automations/gpo_abort_speech.yaml`.
