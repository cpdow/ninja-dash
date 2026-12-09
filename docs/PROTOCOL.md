# Protocol notes

Confidence levels: **Documented** = taken from community notes for another bike (Z900 2025+),
**Verified** = confirmed on a Ninja 500 SE by us (nothing yet), **Unknown**.

Sources: KawaNav `docs/PROTOCOL.md` (decompiled Rideology 2.11.13), the Home Assistant
integration for the Z500, and the wazeology project it references.

## Transport (Documented)

- Bluetooth LE, GATT. Advertised name looks like `Kawasaki-XXXX`.
- Z900 notes say OS-level bonding only, no app-level encryption.
- The Z500 Home Assistant project reports passkey pairing with authenticated reads and writes. The Ninja 500 shares the Z500 platform. In our test the bike was already bonded with the phone, so no prompt appeared. Where a passkey would come from is **Unknown**.
- One app at a time: Rideology must be closed.

| Role | UUID |
| --- | --- |
| BLE5 service | `92FAEC07-C075-4B7C-A6C2-BBD1D1A150F5` |
| Write | `ACF1B15C-10F9-4942-A32D-F9E019B95402` |
| Notify 1 | `3AABBB34-EAC0-40F5-9D50-3A1EE6787136` |
| Notify 2 | `02FAD1BD-358E-441C-B296-FE874AF38A7E` |
| Notify 3 | `5E119EBA-35A7-4463-A7AF-7FA40A302350` |

Scan filter services seen in Rideology: `C5664E44-D60B-4342-8B7B-35BD6AE28E3F`,
`4FBB7609-F50A-40C6-89A9-9BE7EA880E95`, `99EB13AC-42C9-4745-8B76-C30141401CE5`.

## Navigation frame, 35 bytes (Documented, layout cross-checked against examples)

```
idx  0  1  2  3  4 | 5  6  7        8..12  13       14 | 15 16 17   18 19 20 | 21..24 | 25..34
     14 08 00 FF FF | 05 70 FLAG<<4  FF x5  UNIT<<4  FF | 05 71 TURN  DIST(BE) | FF x4  | FF x10
```

- FLAG: 0 navigating, 1 rerouting, 2 arrived, 3 none, 15 n/a. Only 0 and 3 are useful on a Z900.
- UNIT: 0 km, 1 m, 2 mile, 3 ft, 4 yd, 15 n/a. The stock app sends m, or ft/yd for imperial.
- DIST: integer in that unit, rounded to 10 when 10 or more, capped at 9,999,000.
- TURN: 0 straight, 1 left, 2 right, 3 sharp L, 4 sharp R, 5 slight L, 6 slight R, 7 U-turn L, 8 U-turn R, 9 fork L, 10 fork R, 11 fork middle, 12/13 ramp on L/R, 14/15 ramp off L/R, 16/17 merge L/R, 18-29 roundabout clockwise exit 1-12 (left-hand traffic), 30-41 roundabout counter-clockwise exit 1-12 (right-hand traffic, so use these in the USA), 42 departure, 43 destination, 255 none. Waypoint codes 44-55 showed nothing on a Z900.

Examples (all reproduced by `NavFrameTests`):

```
right in 250 m         140800FFFF057000FFFFFFFFFF10FF0571020000FAFFFFFFFFFFFFFFFFFFFFFFFFFFFF
left in 80 m           140800FFFF057000FFFFFFFFFF10FF057101000050FFFFFFFFFFFFFFFFFFFFFFFFFFFF
roundabout exit 2 400m 140800FFFF057000FFFFFFFFFF10FF05711F000190FFFFFFFFFFFFFFFFFFFFFFFFFFFF
clear                  140800FFFF057030FFFFFFFFFFF0FF0571FF000000FFFFFFFFFFFFFFFFFFFFFFFFFFFF
```

## Capabilities (Documented)

Write `1A 00 00`. The reply starts with `1A`. Turn-by-turn is supported unless the high nibble of
byte 12 is `F`. The byte indexing may differ on the Ninja 500, so record the raw reply.

## Status icon frame, 15 bytes (Documented, not implemented here)

`13 0C 00 FF FF 05 00 (BATTERY<<4 | VOICE) (HEADSET<<4 | RIDELOG) FF x6`, sent every 5 s by Rideology.

## Verified on a 2026 Ninja 500 SE ABS ("Kawasaki-EX500J"), 2026-12-09

Raw log: `docs/logs/2026-12-09-ninja500se-dash-test.txt`. The bike had been paired with the phone
before the test, so the link was already bonded.

- **Verified:** all UUIDs in the table above exist, and notifications enable on all three notify
  characteristics. Writes to the write characteristic are acknowledged without an iOS prompt.
- **Verified:** extra service `FEF5` with nine characteristics (unidentified, not written by us).
  Advertisement lists `180A` and `99EB13AC-…`; `180A` was not among discovered services.
- **Verified:** capabilities request `1A 00 00` gets `20 02 C0 1A 00` then
  `1A 0C C1 1A 00` + ten `FF` bytes. All capability fields are `FF` = not available.
- **Verified:** documented nav and clear frames are acknowledged, answered with
  `01 05 <n> FF FF 0A 01 41` (n looks like a rolling counter, +2 per command), and produce no
  change on the dash. The meaning of `0A 01 41` is **Unknown**.
- Reading: the 4.3" TFT on the Ninja 500 SE does not support phone-driven turn-by-turn (owner's
  research; consistent with the above, not independently verified).

## Known unknowns for the Ninja 500 SE

1. Where a pairing passkey would come from, if the bike is not already bonded (it was not needed here).
2. The meaning of the dash's reply messages beyond the capabilities reply.
3. What bike data the notify channels carry, and how it is encoded.
4. Whether Rideology offers navigation on this bike (not checked).
