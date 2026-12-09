# Experiments

Bike stationary, ignition on, Rideology force-quit. Raw log:
`docs/logs/2026-12-09-ninja500se-dash-test.txt`.

## Result of the first session (2026-12-09, 2026 Ninja 500 SE ABS)

**Conclusion: the dash does not display turn-by-turn from a phone.** Very likely, not proven by an
official statement. All our evidence points the same way.

### 1. Discovery: passed

- [x] Bike appears as `Kawasaki-EX500J` (RSSI about -79 dBm at the time; move the phone closer).
- [x] Connects, and reconnects reliably.
- [x] Services found: `FEF5` (nine characteristics, unidentified, never written) and the documented
      BLE5 service `92FAEC07-…`.
- [x] Documented write characteristic `ACF1B15C-…` present.
- [x] All three documented notify characteristics present; notifications enable without error.
- [x] No iOS pairing prompt. The bike had already been paired with this phone weeks earlier, so the
      link was already bonded.
- Advertised services: `180A` and `99EB13AC-…` (one of the known scan services). `180A` did not
  appear in the discovered services.

### 2. Capabilities: nothing available

- Request `1A 00 00` was acknowledged, with replies on notify `3AABBB34-…`:
  - `20 02 C0 1A 00` (looks like an acknowledgement)
  - `1A 0C C1 1A 00` followed by ten `FF` bytes (15 bytes total)
- Every capability byte is `FF` ("not available" in this protocol), so the app reports turn-by-turn
  and status icons unsupported.
- Caveat: another request (`1D`) on the Z500 has a similarly all-`FF` payload in the Home Assistant
  project, so all-`FF` alone is not conclusive. Byte positions come from Z900 notes.

### 3. Test frames: no visible effect

- Sent Right 250 m (several times), Right 580 m, and Clear, using the documented frames.
- Every write was acknowledged. The dash replied about a second later with `01 05 <n> FF FF 0A 01 41`,
  the same shape for nav and clear frames and for different distances. The third byte increases by
  2 each time (`C3`, `C5`, `C7`, `C9`, `CB`), which looks like a rolling sequence number.
  The meaning of `0A 01 41` is unknown.
- The dash showed nothing.

### Why

The owner's research indicates the Ninja 500 SE has a 4.3" TFT, which lacks features, including
turn-by-turn, that the larger 5" dash on bigger bikes has. This was not independently verified, but
the results above agree with it.

## Open questions

- Whether Rideology offers any Navigation on this bike (not yet checked).
- The meaning of the `0A 01 41` replies and of the other dash replies.
- What bike data the notify channels carry (speed, RPM, temperatures), and whether it's readable
  for telemetry. Next experiment: read-only requests used by Rideology at connect.

## Template for future sessions

- [ ] What was tested, and the exact steps
- [ ] Raw log saved under `docs/logs/`
- [ ] What happened on the dash and in the log
