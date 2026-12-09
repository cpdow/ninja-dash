# Ninja Dash

An iPhone app project to show turn-by-turn navigation on the factory TFT dash of a
2026 Kawasaki Ninja 500 SE ABS, without going through Kawasaki's Rideology app.
Ride logging, telemetry and maintenance tracking are planned for later.

**Status: untested scaffold.** The code has not been compiled or run, and nothing has been
tried on a real bike. The first goal is to find out whether the Ninja 500 dash accepts
the same navigation frames as Kawasaki's other BLE5 dashes.

## Safety

- Run all experiments with the bike stationary.
- This is unofficial and unaffiliated with Kawasaki. Kawasaki states Rideology is not meant to be used while riding.
- Only documented frames are sent. The app has no raw-write feature on purpose.
- Directions can be late or wrong. Never rely on this as a safety system.

## Quick start (Mac with Xcode 15+)

```bash
brew install xcodegen
xcodegen generate          # creates NinjaDash.xcodeproj from project.yml
open NinjaDash.xcodeproj
```

1. Set your team under Signing & Capabilities and change the bundle ID (`com.example.ninjadash`).
2. Run on a physical iPhone (Bluetooth does not work in the simulator).
3. Force-quit Rideology on the phone. The dash talks to one app at a time.
4. Unit tests for the frame encoder: `swift test` in the repo root.

## First experiments

Follow `docs/EXPERIMENTS.md` and record the results there. In short:

1. Scan, connect, and read the service and characteristic list in the log.
2. Check whether the documented UUIDs exist on your bike.
3. Request capabilities and see whether turn-by-turn is reported as supported.
4. Send one test frame and see whether the dash shows it.

## Layout

| Path | Purpose |
| --- | --- |
| `Sources/DashProtocol` | Pure Swift frame encoding and parsing, no Bluetooth dependency |
| `Tests/DashProtocolTests` | Tests using the documented example frames |
| `App` | SwiftUI test app with CoreBluetooth |
| `docs/PROTOCOL.md` | What is known, with confidence levels |
| `docs/EXPERIMENTS.md` | Checklist and results log |
| `docs/ROADMAP.md` | Planned phases |

## Credits and licensing

The protocol facts here come from the community notes in
[KawaNav](https://github.com/Darthbob/kawa-nav) (GPL-3.0) and the
[Home Assistant integration](https://github.com/Zen3515/homeassistant-kawasaki-rideology-ble).
The code in this repo is written from scratch and does not copy theirs. Choose a license for
this repo yourself; if you later copy code from a GPL project, the GPL applies to your repo too.
