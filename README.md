# GPO 746 Rotary AI Voice Satellite (`GPO_AI`)

Convert a vintage **British GPO 746 rotary dial telephone** into a local-first **Home Assistant Assist voice satellite** using a **Seeed Studio ReSpeaker Lite (XIAO ESP32-S3)**, a **TB6612FNG H-bridge motor driver** for authentic UK double-ring bell cadence, and **ESPHome + Piper TTS + Faster-Whisper**.

---

## Features

- **Authentic 1980s UK Telephone Experience:**
  - Continuous 350 Hz UK dial tone (`F4`) on handset lift until dialling begins.
  - Real rotary pulse counting (`GPIO38`) and off-normal shunt detection (`GPIO39`) with a uniform `2.2s` multi-digit buffer so both single-digit speed dials and multi-digit service numbers work naturally.
  - Mechanical bell ringing driven by a TB6612FNG H-bridge (`GPIO6` / `GPIO7`) reproducing classic UK double-ring cadence (`30ms` half-cycles).
  - Double hook-flash (`80ms–1200ms` cradle tap) for instant direct connection to your AI voice assistant (`quick_voice_script`).
- **Complete Home Assistant Exchange Directory:**
  - `0` — Spoken Speed Dial Directory
  - `1` / `100` — Exchange Operator handoff into your AI voice assistant
  - `123` — Looping 1980s UK Speaking Clock with real `800 Hz` pips
  - `2` / `142` — Weather briefing
  - `3` — Solar / battery energy briefing
  - `4` — Home heating and room temperature briefing
  - `5` — EV / UPS / battery status briefing
  - `111`, `141`, `147` / `1471`, `151`, `160`, `17070`, `192`, `404`, `666`, `746`, `888`, `180`, `0898`, `118`, `222` / `333`, `000` / `01`, `1977`, `2000`
  - `999`, `112` (rotating European dispatch accents: French, German, Spanish, Italian), `911` (US dispatch parody)
- **Clean Audio & Session Management:**
  - Hardware speaker mute enforcement whenever on-hook, dialling, or aborted.
  - Explicit media player reset between rotary calls to prevent TTS stream overlap.
  - Graceful `on_end` voice assistant teardown to prevent lingering continuous STT sessions.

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
└── homeassistant/
    ├── automations/
    │   ├── gpo_rotary_speed_dial.yaml
    │   └── gpo_abort_speech.yaml
    └── scripts/
        └── gpo_phone_callbacks_example.yaml
```

---

## Quick Start

1. **Hardware Build:** Follow [`docs/BUILD_GUIDE.md`](docs/BUILD_GUIDE.md) to wire the GPO 746 hook switch, rotary dial contacts, handset receiver/transmitter, and magneto ringer coils to the ReSpeaker Lite ESP32-S3 and TB6612FNG driver.
2. **Flash ESPHome:** Copy `esphome/secrets.example.yaml` to `esphome/secrets.yaml`, fill in your Wi-Fi and ESPHome API encryption key, and flash `esphome/telephone.yaml` to your ESP32-S3.
3. **Configure Home Assistant:**
   - Adopt the **GPO Voice Satellite** device in **Settings → Devices & Services → ESPHome**.
   - Assign your preferred Assist pipeline (e.g. Faster-Whisper STT + local LLM / Conversation agent + Piper TTS with `en_GB-alba-medium`).
   - Import `homeassistant/automations/gpo_rotary_speed_dial.yaml` and `homeassistant/automations/gpo_abort_speech.yaml`.
   - (Optional) Adapt `homeassistant/scripts/gpo_phone_callbacks_example.yaml` for incoming ring notifications and callbacks.

---

## Safety Note

This project connects to Home Assistant over your local network and is **not** connected to the Public Switched Telephone Network (PSTN). Emergency numbers (`999`, `112`, `911`) trigger parody messages only—always use a mobile or landline phone in a real emergency.
