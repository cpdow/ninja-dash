# Roadmap

## Phase 0: protocol bring-up (this scaffold)
Scan, connect, log GATT, capabilities request, send one test frame.

## Phase 1: navigation
- iOS cannot read Google Maps or Apple Maps guidance, so build our own guidance layer.
- Route with MapKit (MKDirections) first; evaluate Google routes only after checking their terms.
- Core Location in the background with a step-tracking engine: current step, distance to next maneuver, off-route detection and reroute.
- Map MapKit and routing step types to dash maneuver codes. Use counter-clockwise roundabouts for US right-hand traffic.
- Throttle updates, send on change, clear on arrival.
- Background modes: Bluetooth central and location; CoreBluetooth state restoration for reconnects.
- Auto-reconnect when the bike is switched on.

## Phase 2: ride logging
GPX-style tracks, speed, lean angle and acceleration from Core Motion, ride stats, export.

## Phase 3: maintenance
Mileage and date-based service items, reminders, odometer entry.

## Phase 4: bike telemetry
Read the notify characteristics. The Home Assistant Z500 integration shows speed, RPM and temperature are available over Rideology BLE, so decode them for the Ninja 500 once Phase 0 passes.
