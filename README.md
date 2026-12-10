# Ninja Dash

An iPhone companion app for a 2026 Kawasaki Ninja 500 SE ABS: ride logging, maintenance
tracking and, where the bike allows, telemetry. It works without Kawasaki's Rideology app.

## Where the project stands

The original goal was turn-by-turn navigation on the factory TFT dash. **Testing on the real bike
shows this does not work on the Ninja 500 SE.** Findings (details in `docs/EXPERIMENTS.md`):

- The dash speaks the same Bluetooth protocol family as Kawasaki's larger bikes: the documented
  service and characteristic UUIDs are all present, and it accepts and answers commands.
- Its capabilities reply reports nothing available, and a correctly built navigation frame is
  acknowledged but never shown. The bike had been paired with the phone beforehand.
- The Ninja 500 SE has the smaller 4.3" TFT, which the owner's research indicates lacks turn-by-turn
  that the larger 5" dash has. We have not independently confirmed that, but our results agree.

So the project is changing direction. See `docs/ROADMAP.md`. The existing app stays as a
diagnostic tool for exploring what the dash does and doesn't share.

**Status:**
- The Bluetooth diagnostic screen builds and runs on an iPhone and connects to the bike.
- Ride logging (record, ride list, map and speed chart, GPX export) is scaffolded but untested.
- Maintenance tracking and telemetry are not started.

The app has three tabs: Record, Rides and Bike (Bluetooth connection, with a collapsed Diagnostics section).

## Safety

- Run all dash experiments with the bike stationary.
- This is unofficial and unaffiliated with Kawasaki. Kawasaki states Rideology is not meant to be used while riding.
- Only documented frames are sent. The app has no raw-write feature on purpose.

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

## Layout

| Path | Purpose |
| --- | --- |
| `Sources/DashProtocol` | Pure Swift frame encoding and parsing, no Bluetooth dependency |
| `Sources/RideCore` | Pure Swift ride math: distance, stats, GPX export |
| `Tests/` | Unit tests for both packages (`swift test`) |
| `App` | SwiftUI app: ride logging with CoreLocation and SwiftData, plus CoreBluetooth diagnostics |
| `docs/PROTOCOL.md` | What is known, with confidence levels |
| `docs/EXPERIMENTS.md` | Experiment checklist and recorded results |
| `docs/logs` | Raw logs from bike tests |
| `docs/ROADMAP.md` | Planned phases |

## Credits and licensing

The protocol facts here come from the community notes in
[KawaNav](https://github.com/Darthbob/kawa-nav) (GPL-3.0) and the
[Home Assistant integration](https://github.com/Zen3515/homeassistant-kawasaki-rideology-ble).
The code in this repo is written from scratch and does not copy theirs. Choose a license for
this repo yourself; if you later copy code from a GPL project, the GPL applies to your repo too.
