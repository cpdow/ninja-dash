# Roadmap

## Phase 0: protocol bring-up (done)
Connect to the dash, log GATT, request capabilities, send test frames. Result: the dash is
reachable and answers commands, but does not support phone-driven turn-by-turn on this bike.
See `docs/EXPERIMENTS.md`.

## Phase 1: ride logging (next)
Phone-only, no dash needed.
- Core Location tracks in the background, speed, distance, elevation, ride start/stop.
- Core Motion for lean angle and acceleration.
- Ride list, ride detail with map and speed graph, GPX export.
- Storage with SwiftData.

## Phase 2: maintenance
- Mileage-based and date-based service items (oil, chain, brake fluid, tires, coolant).
- Odometer entry, reminders as local notifications, service history.

## Phase 3: bike telemetry
- Read-only requests to learn what the dash shares (speed, RPM, temperatures, odometer).
- The Home Assistant Z500 integration reads these over the same BLE service, so it is plausible,
  but the data format on the Ninja 500 SE is unverified.
- Tie telemetry into ride logs and maintenance (automatic mileage).
- Keep the existing diagnostic screen for experiments.

## Phase 4 (optional): navigation off the dash
- Phone-mounted display with voice prompts through a helmet headset.
- Route with MapKit; Core Location step tracking, off-route detection and rerouting.
- Only worth building if existing navigation apps don't cover what you want.

## Parked: dash navigation
Revisit only if a Rideology or firmware update adds navigation to this dash. If it does, the
frame encoder in `Sources/DashProtocol` and the notes in `docs/PROTOCOL.md` are ready to use.
