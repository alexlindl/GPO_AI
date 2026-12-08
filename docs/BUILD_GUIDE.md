# Step-by-Step Build & Setup Guide

This guide walks through converting a vintage **GPO 746 rotary telephone** into a local Home Assistant voice satellite using a **Seeed Studio ReSpeaker Lite (XIAO ESP32-S3)** and a **TB6612FNG dual H-bridge driver**.

---

## 1. Bill of Materials

- **Vintage GPO 746 Rotary Telephone** (with working hook switch, rotary dial, carbon/dynamic handset capsule, and twin-coil magneto bell)
- **Seeed Studio ReSpeaker Lite** (with XIAO ESP32-S3 module soldered/mounted)
- **TB6612FNG Dual Motor Driver Breakout** (used to drive the AC magneto ringer bell from DC)
- **USB-C Power Supply** (`5V 2A` minimum; also provides the `5V` VM motor supply for the ringer driver)
- **Jumper wires / JST connectors / heat-shrink tubing**
- **Optional:** 3D-printed internal mounting sled to secure the ReSpeaker Lite and TB6612FNG inside the GPO 746 chassis

---

## 2. Inspect & Isolate the GPO 746 Internal Wiring

1. **Unplug and open the case:** Remove the handset cord from the base if needed, loosen the baseplate screws, and lift off the upper shell.
2. **Disconnect the original line cord and bell capacitor circuit:**
   - Remove the old BT/GPO line cord terminals so the telephone is completely isolated from any wall socket.
   - Disconnect the internal bell capacitor from the ringer coils so the TB6612FNG drives the ringer coils directly with clean square-wave polarity reversals.
3. **Identify the four subsystems inside the GPO 746:**
   - **Handset Earpiece (Receiver):** Two wires leading to the earpiece capsule.
   - **Handset Mouthpiece (Transmitter):** Two wires leading to the microphone capsule. *(Note: Original carbon granule transmitters require a bias resistor or replacement with a small electret/dynamic capsule wired to the ReSpeaker Lite mic input; if using the ReSpeaker Lite onboard/external I2S mic path, verify clean audio levels.)*
   - **Cradle Hook Switch:** Normally-open/normally-closed leaf contacts actuated when lifting the handset.
   - **Rotary Dial Mechanism (Two Independent Switch Pairs):**
     - **Off-Normal / Shunt Contacts:** Close as soon as the finger wheel is rotated off its rest position and stay closed until the dial returns to rest.
     - **Pulse Contacts:** Open and close once per dial pulse as the dial winds back (`1` pulse for `1`, ..., `10` pulses for `0`).
   - **Ringer Bell Coils:** Two series-connected coils driving the striker hammer between the two brass gongs.

---

## 3. GPIO Pinout & Wiring Table

### A. ReSpeaker Lite (XIAO ESP32-S3) I2S Audio (Pre-Wired on Carrier)
These pins are defined in `esphome/telephone.yaml`:
- **I2S Speaker Out (`i2s_out`):**
  - `LRCLK`: `GPIO13`
  - `BCLK`: `GPIO12`
  - `DOUT`: `GPIO11`
- **I2S Microphone In (`i2s_in`):**
  - `LRCLK`: `GPIO14`
  - `BCLK`: `GPIO10`
  - `MCLK`: `GPIO2`
  - `DIN`: `GPIO1`

### B. Hook Switch & Rotary Dial Inputs
All three switch inputs use `INPUT_PULLUP` and switch to `GND`:

| GPO 746 Switch | ESP32-S3 GPIO | Pull Mode | Logic / Notes |
| :--- | :--- | :--- | :--- |
| **Hook Switch** | `GPIO4` | `INPUT_PULLUP` (`inverted: true`) | `ON` when handset is lifted off-hook |
| **Dial Off-Normal (Shunt)** | `GPIO39` | `INPUT_PULLUP` (`inverted: true`) | `ON` while finger wheel is rotating |
| **Dial Pulse Contact** | `GPIO38` | `INPUT_PULLUP` (`inverted: false`) | Counts pulses while `GPIO39` is `ON` |
| **Common Switch Return** | `GND` | Common ground | Connect one side of each switch to `GND` |

### C. Ringer Bell Driver (`TB6612FNG`)

| TB6612FNG Pin | Connect To | Purpose |
| :--- | :--- | :--- |
| `VCC` | `3V3` (ESP32-S3) | Logic supply |
| `VM` | `5V` (USB VBUS) | Ringer coil drive voltage |
| `GND` | `GND` | Common ground |
| `STBY` | `3V3` | Enable driver outputs |
| `AIN1` | `GPIO6` | Ringer phase A (`ringer_in1`) |
| `AIN2` | `GPIO7` | Ringer phase B (`ringer_in2`) |
| `PWMA` | `3V3` | Full-duty square-wave drive |
| `AO1` & `AO2` | GPO 746 Ringer Coils | Alternates polarity every `30ms` for UK double-ring |

---

## 4. Flash ESPHome Firmware

1. Copy `esphome/secrets.example.yaml` to `esphome/secrets.yaml` and populate:
   - `wifi_ssid`
   - `wifi_password`
   - `api_encryption_key` (generate via ESPHome or `openssl rand -base64 32`)
2. Open `esphome/telephone.yaml` in the **ESPHome Device Builder** (or CLI: `esphome run esphome/telephone.yaml`).
3. Connect the XIAO ESP32-S3 via USB-C for the initial flash (subsequent updates work wirelessly over OTA).
4. Once booted, verify in the ESPHome logs that Wi-Fi connects and `Handset Off-Hook` changes state cleanly when lifting and replacing the handset.

---

## 5. Home Assistant & Voice Pipeline Setup

1. **Adopt the Satellite:**
   - Go to **Settings → Devices & Services → ESPHome** and configure **GPO Voice Satellite**.
   - Open the device page and assign your **Assist Pipeline** (e.g., Faster-Whisper for STT, your preferred Conversation agent, and Piper TTS with `en_GB-alba-medium`).
2. **Verify Piper Voices:**
   - Ensure `en_GB-alba-medium` is installed in Wyoming Piper.
   - Optional regional/international voices used by easter eggs (`en_GB-southern_english_female-low`, `en_GB-northern_english_male-medium`, `en_US-lessac-medium`, `fr_FR-siwis-medium`, `de_DE-thorsten-medium`, `es_ES-davefx-medium`, `it_IT-paola-medium`) download automatically on first use when Piper has internet access.
3. **Import Automations:**
   - Create two automations in **Settings → Automations & Scenes** using **Edit in YAML**:
     - `homeassistant/automations/gpo_rotary_speed_dial.yaml`
     - `homeassistant/automations/gpo_abort_speech.yaml`
   - Adjust the briefing script entity names (`script.gpo_phone_weather_briefing`, `script.get_energy_and_predbat_briefing`, `script.get_house_and_car_status`) to match your own Home Assistant scripts, or replace them with your own template responses.

---

## 6. Testing & Verification Checklist

- **Dial Tone:** Lift the handset → hear a steady `350 Hz` UK dial tone.
- **Ringer Test:** With the handset on-hook, press **Test Ring Bell (UK Cadence)** on the ESPHome device page → hear an authentic UK *ring-ring... ring-ring* bell cadence.
- **Quick AI Connect:** Lift the handset and briefly tap the cradle hook (`80ms–1200ms` double hook-flash) → hear the `A5` ready chirp and speak directly to your AI assistant.
- **Rotary Speed Dial:** Lift the handset and dial `0` (Speed Dial Menu), `123` (Speaking Clock with 800 Hz pips), `746` (Secret Intelligence easter egg), or `888` (Comedy Exchange).
- **Clean Interrupt:** While any message is speaking, spin the dial or hang up → audio stops immediately without overlap.
