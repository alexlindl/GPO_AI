# Step-by-Step Build & Setup Guide

<img width="400" height="300" alt="GPO_Build" src="https://github.com/user-attachments/assets/e8a83052-3e1a-46a1-8af6-b836b0b13fa2" />

This guide covers the complete internal strip-down, re-wiring, `12V` ringer power stage, firmware flashing, and Home Assistant configuration to convert a vintage **1970s GPO 746 rotary telephone** into a local Assist voice satellite using an **ESP32-S3-DevKitC-1**, external **I2S DAC/amplifier**, external **I2S microphone ADC/preamp**, **`5V -> 12V` step-up boost converter**, and a **TB6612FNG dual H-bridge**.

---

## 1. Bill of Materials

- **Vintage GPO 746 Rotary Telephone:** Must have a mechanically sound rotary dial, cradle hook switch, earpiece capsule, and twin-coil bell assembly.
- **ESP32-S3-DevKitC-1:** `16MB` Flash, Octal PSRAM (`N16R8` variant).
- **USB Type-C Female 6-Pin `2.54mm` Breakout PCB:** Provides clean, strain-relieved `5V` (`VBUS`) and `GND` power entry at the rear cord grommet.
- **Mini DC Step-Up Boost Converter (`3.7V-5V` to `12V`):** Configured for **`12V` output** to drive the ringer H-bridge (`VM`) with crisp mechanical bell strikes.
- **Bulk Electrolytic Decoupling Capacitor (`470 uF-1000 uF`, `16V` or `25V` rated):** Placed across the `12V` boost output (`VM`) and `GND` to absorb `30ms` coil-switching current spikes and prevent switching noise on the `5V` audio rail.
- **TB6612FNG Dual H-Bridge Motor Driver:** Drives the original AC magneto bell coils from the `12V` boosted rail (`13.5V` max rating on `VM`).
- **External I2S DAC + Mono Amplifier:** e.g., **MAX98357A** breakout board to drive the original GPO 746 earpiece receiver.
- **External I2S Audio ADC + Electret Microphone Preamp:** e.g., **PCM1808** I2S ADC module (with `MCLK`) paired with an electret mic preamp board, plus a **replacement electret microphone capsule** for the handset mouthpiece.
- **5V 2A+ USB-C Power Supply & Hookup Wire:** Clean `5V` supply capable of handling ESP32-S3 Wi-Fi bursts plus `12V` ringer step-up current, `22-26 AWG` stranded wire, heat-shrink tubing, and an optional 3D-printed internal mounting sled.
- **3D-Printed Mounting & Strain Relief (`hardware/openscad/`):**
  - `gpo746_electronics_sled.scad` — Internal baseplate sled holding the ESP32-S3-DevKitC-1, TB6612FNG, `12V` boost module, external I2S audio boards, and `VM` capacitor tie-downs.
  - `gpo746_usb_cable_keep.scad` — Rear line-cord grommet plug and clamping lid cradling the USB Type-C 6-pin `2.54mm` breakout PCB (or an S-bend captive cable).

---

## 2. Internal Strip-Down & Isolation

Vintage GPO 746 telephones use an anti-sidetone induction coil, a large bell capacitor, and shared terminal strips designed for a `50V DC` / `75V AC` PSTN line. Leaving any part of the legacy speech/bell network connected will cause ground loops, audio crosstalk, or damage the `3.3V` ESP32-S3 GPIO pins.

1. **Open the Chassis:**
   - Loosen the two captive screws underneath the baseplate and lift off the upper ABS shell.
   - Photograph the internal terminal block for reference before disconnecting wires.
2. **Remove Legacy Line & Passive Components:**
   - Disconnect and remove the external PSTN wall cord and grommet (route your USB-C power entry here).
   - Disconnect the **legacy bell capacitor** (`1.8 uF` or `2.2 uF` block) from the ringer circuit—the `TB6612FNG` drives the coils directly with `30ms` square-wave polarity reversals.
   - Disconnect any **spark-quench capacitor/resistor network** wired across the rotary dial pulse contacts so `GPIO38` receives clean digital edges.
   - Isolate and bypass the **induction coil (transformer)** and resistor/rectifier network on the main terminal board so every subsystem below is wired point-to-point to your new electronics.

---

## 3. Re-Wiring Each GPO 746 Subsystem

### A. Power Entry, `12V` Boost Converter, & Decoupling Capacitor

1. **USB Type-C 6-Pin Breakout (`5V` Main Rail):**
   - Mount the USB Type-C 6-pin `2.54mm` breakout board securely at the rear cable entry.
   - Wire `VBUS` (`+5V`) and `GND` to feed the **ESP32-S3-DevKitC-1 (`5V` / `GND`)**, the **I2S DAC/amp**, and the **`VIN` / `GND`** input of the mini DC boost converter.
2. **Configure & Verify `12V` Boost Output Before Connecting:**
   - Set the mini DC boost converter jumper/pads for **`12V` output** (staying safely below the `TB6612FNG` `13.5V` maximum `VM` limit).
   - Power on briefly and verify `~12.0V` between `VOUT` and `GND` with a multimeter **before** connecting `TB6612FNG` `VM`.
3. **Install the `12V` `VM` Decoupling Capacitor:**
   - Connect a **`16V` or `25V` rated electrolytic capacitor** (`470 uF-1000 uF`) across **`VM` (`+`)** and **`GND` (`-`)** right at the `TB6612FNG` / boost output.
   - **Important:** Never wire a polarized capacitor across the reversing `AO1` / `AO2` bell coil outputs—it must sit strictly on the DC `VM` / `GND` supply rail.

### B. Ringer Bell Coils — Re-Wire in Parallel for `12V` H-Bridge Drive

From the factory, the two `500 ohm` bell coils on a GPO 746 are wired **in series** (`~1000 ohm` total) for `75V AC` exchange ringing. Re-strapping them **in parallel** (`~250 ohm` total) driven at **`12V`** from the `TB6612FNG` delivers a loud, authentic mechanical ring.

1. Locate the link strap connecting the two ringer coils in series on the bell assembly/terminal block and disconnect it.
2. Re-wire the two coils **in parallel** (`~250 ohm` combined impedance) across `AO1` and `AO2` of the `TB6612FNG`.
3. **Verify Coil Polarity:** Both coils must push and pull the armature together in phase. If the hammer vibrates weakly instead of striking both gongs cleanly, reverse the two leads of **one** coil only.

### C. Handset Cord & Audio Modules (Earpiece + Replacement Electret Mic)

The GPO 746 curly handset cord has **4 internal conductors** (`white`, `red`, `green`, `blue`—verify continuity with a multimeter). Keep the speaker pair and microphone pair completely separate (do not share a common ground between the bridged mono amp output and the mic preamp):

1. **Earpiece Speaker Pair (2 wires):**
   - Connect the **MAX98357A** speaker outputs (`+` and `-`) directly to the two conductors leading to the original GPO 746 **earpiece capsule**.
2. **Mouthpiece Microphone Pair (2 wires):**
   - The original GPO carbon-granule transmitter capsule cannot work cleanly with a low-voltage I2S ADC/preamp. Unscrew the mouthpiece cap, remove the carbon capsule, and fit a **small electret condenser mic capsule** inside the cup.
   - Wire the remaining **two isolated conductors** of the curly cord between the electret mic capsule (observing `+` and `GND` polarity) and your **electret mic preamp -> PCM1808 I2S ADC** input.

### D. Cradle Hook Switch & Rotary Dial Contacts

All three mechanical switches operate as dry contacts pulling ESP32-S3 `INPUT_PULLUP` pins to `GND`:

1. **Cradle Hook Switch (`GPIO4`):**
   - Identify the leaf-spring contact pair that **closes** when the handset is lifted off the cradle.
   - Connect one side to `GND` and the other side to `GPIO4`.
2. **Rotary Dial Off-Normal / Shunt Contact (`GPIO39`):**
   - Locate the dial switch pair that **closes** as soon as the finger wheel moves off its rest stop and remains closed until the wheel returns fully.
   - Connect one side to `GND` and the other side to `GPIO39`.
3. **Rotary Dial Pulse Contact (`GPIO38`):**
   - Locate the cam-driven switch pair that **opens** once for each dial pulse as the wheel unwinds (`1` pulse for digit `1`, ..., `10` pulses for digit `0`).
   - Ensure any legacy spark-quench RC network across the pulse contacts is disconnected, then wire one side to `GND` and the other side to `GPIO38`.

---

## 4. Complete Wiring & GPIO Pinout Table

### A. Power Distribution & `12V` Ringer Stage

| From | To | Signal / Notes |
| :--- | :--- | :--- |
| **USB-C 6-Pin Breakout (`VBUS`)** | ESP32-S3 `5V`, I2S Amp `VIN`, Boost `VIN` | Main `5V` DC input rail |
| **USB-C 6-Pin Breakout (`GND`)** | ESP32-S3 `GND`, Boost `GND`, `TB6612FNG` `GND`, Audio `GND` | Star / common ground reference |
| **Boost Converter (`VOUT` = `12V`)** | `TB6612FNG` `VM` + Decoupling Cap (`+`) | `12V` ringer drive supply (`<= 13.5V` max) |
| **Decoupling Cap (`-`)** | `TB6612FNG` `GND` | `470 uF-1000 uF`, `16V-25V` electrolytic |
| **ESP32-S3 `3V3`** | `TB6612FNG` `VCC`, `STBY`, `PWMA` | Enables `3.3V` logic & full-duty H-bridge drive |
| **ESP32-S3 `GPIO6` / `GPIO7`** | `TB6612FNG` `AIN1` / `AIN2` | Alternates coil polarity every `30ms` |
| **`TB6612FNG` `AO1` & `AO2`** | Parallel GPO 746 Bell Coils | Twin `500 ohm` coils strapped in parallel (`~250 ohm`) |

### B. I2S Audio Modules (`ESP32-S3-DevKitC-1`)

| Module | Module Pin | ESP32-S3 Pin | Notes |
| :--- | :--- | :--- | :--- |
| **I2S DAC / Amp** (e.g., MAX98357A) | `DIN` | `GPIO11` | `i2s_out` serial data |
| **I2S DAC / Amp** | `BCLK` | `GPIO12` | `i2s_out` bit clock |
| **I2S DAC / Amp** | `LRC` / `LRCLK` | `GPIO13` | `i2s_out` word select |
| **I2S DAC / Amp** | `VIN` / `GND` | `5V` / `GND` | Speaker amplifier supply |
| **I2S Mic ADC** (e.g., PCM1808) | `DOUT` | `GPIO1` | `i2s_in` serial data (`DIN` on ESP32) |
| **I2S Mic ADC** | `BCK` / `BCLK` | `GPIO10` | `i2s_in` bit clock |
| **I2S Mic ADC** | `LRCK` / `LRCLK` | `GPIO14` | `i2s_in` word select |
| **I2S Mic ADC** | `SCKI` / `MCLK` | `GPIO2` | `i2s_in` master clock |
| **I2S Mic ADC & Preamp** | `VCC` / `GND` | `3V3` (or `5V` per board) / `GND` | Check module logic level (`3.3V` I2S) |

### C. Hook Switch & Rotary Dial Inputs

| GPO 746 Switch | ESP32-S3 Pin | Pull Mode | Active State |
| :--- | :--- | :--- | :--- |
| **Hook Switch** | `GPIO4` | `INPUT_PULLUP` (`inverted: true`) | `ON` when handset lifted |
| **Dial Off-Normal (Shunt)** | `GPIO39` | `INPUT_PULLUP` (`inverted: true`) | `ON` while dial rotates |
| **Dial Pulse Contact** | `GPIO38` | `INPUT_PULLUP` (`inverted: false`) | Pulses counted while `GPIO39` is `ON` |
| **Switch Common** | `GND` | Common ground | Shared ground return for all 3 switches |

---

## 5. Flashing ESPHome Firmware

1. Create `esphome/secrets.yaml` from the template:
   ```bash
   cp esphome/secrets.example.yaml esphome/secrets.yaml
   ```
   Fill in `wifi_ssid`, `wifi_password`, and a 32-byte base64 `api_encryption_key` (`openssl rand -base64 32`).
2. Open `esphome/telephone.yaml` in **ESPHome Device Builder** (or run `esphome run esphome/telephone.yaml`).
3. Connect the **ESP32-S3-DevKitC-1** via USB-C for the initial flash. Subsequent firmware updates can be pushed wirelessly over OTA.

---

## 6. Home Assistant & Assist Pipeline Configuration

1. **Adopt the Satellite:**
   - Navigate to **Settings -> Devices & Services -> ESPHome** and configure **GPO Voice Satellite**.
   - Open the device page and assign your **Assist Pipeline** (e.g., local Faster-Whisper for STT, your preferred Conversation agent, and Piper TTS set to `en_GB-alba-medium`).
2. **Verify Piper Voices:**
   - Ensure `en_GB-alba-medium` is downloaded in Wyoming Piper.
   - Optional regional and international voices (`en_GB-southern_english_female-low`, `en_GB-northern_english_male-medium`, `en_US-lessac-medium`, `fr_FR-siwis-medium`, `de_DE-thorsten-medium`, `es_ES-davefx-medium`, `it_IT-paola-medium`) download automatically on first use when Piper has internet access.
3. **Import Automations:**
   - In **Settings -> Automations & Scenes**, create two automations using **Edit in YAML**:
     - `homeassistant/automations/gpo_rotary_speed_dial.yaml`
     - `homeassistant/automations/gpo_abort_speech.yaml`
   - Update the custom briefing script calls (`script.gpo_phone_weather_briefing`, `script.get_energy_and_predbat_briefing`, `script.get_house_and_car_status`) to match your own Home Assistant scripts or replace them with your own template text.

---

## 7. Verification & Testing Checklist

- **12V Boost & Dial Tone:** Lift the handset -> hear a steady `350 Hz` UK dial tone (`F4`) with zero hum from the boost converter.
- **Ringer Cadence (`12V`):** With the handset on-hook, press **Test Ring Bell (UK Cadence)** on the ESPHome device page -> hear a crisp, loud twin-gong UK *ring-ring ... ring-ring* cadence without drooping the `5V` rail.
- **Quick AI Connect:** Lift the handset and briefly tap the cradle hook (`80ms-1200ms`) -> hear the `A5` ready chirp and speak directly to your AI assistant; confirm the session closes cleanly after your reply without opening a trailing STT run.
- **Rotary Speed Dial:** Lift the handset and dial `0` (Speed Dial Menu), `123` (Speaking Clock with `800 Hz` pips), `746` (Secret Intelligence easter egg), or `888` (Comedy Exchange).
- **Instant Interrupt:** While any announcement or joke is playing, spin the dial or hang up -> playback stops immediately with no overlapping audio.
