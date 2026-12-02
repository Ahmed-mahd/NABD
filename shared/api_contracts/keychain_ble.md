# NABD keychain ↔ patient app: Bluetooth Low Energy contract (DRAFT)

**Status:** Proposed by Ali on 2026-12-02. Ali owns both sides (ESP32 firmware and patient app).
**Needs input from:** Mark (device registry), Ahmed (how vitals reach the AI Safety Gateway), Fadi (live vitals in the doctor app), the clinical reviewer (wording).
**Patient app today:** uses `MockKeychainRepository`, which follows this contract's data rules.

## Hardware
ESP32 + MAX30102 (heart rate and SpO₂) + MAX30205 (skin temperature), from the project proposal. **Prototype, not a certified medical device**; every screen showing readings says so.

## Advertising
- Device name: `NABD-XXXX`, where `XXXX` is the last 4 hex digits of the Bluetooth address. The app lists only names starting with `NABD-`.
- Advertise the Heart Rate service UUID so the app can filter scans by service, not only by name.

## GATT services (Bluetooth SIG standard services)
Standard services mean standard tools (for example nRF Connect) can test the firmware before the app exists, and the data format is already specified by the Bluetooth SIG.

| Service | UUID | Characteristic | UUID | Properties |
|---|---|---|---|---|
| Heart Rate | `0x180D` | Heart Rate Measurement | `0x2A37` | Notify |
| Pulse Oximeter | `0x1822` | PLX Continuous Measurement | `0x2A5F` | Notify |
| Health Thermometer | `0x1809` | Temperature Measurement | `0x2A1C` | Indicate |
| Battery | `0x180F` | Battery Level | `0x2A19` | Read, Notify |
| Device Information | `0x180A` | Model Number, Firmware Revision | `0x2A24`, `0x2A26` | Read |

## Data rules (both sides must follow)
1. **Units:** heart rate in bpm, SpO₂ in %, temperature in °C.
2. **Missing or invalid is explicit.** If the sensor has no skin contact or a value fails the firmware's checks, send the standard "contact not detected" / "measurement unavailable" flags. **Never send a default number** (such as 0 or the last good value). The app maps these to `MeasurementStatus.noContact` / `unavailable` and shows text, never a number.
3. **Timestamps:** the app stamps each reading on arrival (the keychain has no real-time clock).
4. **Rate:** about one reading every 2 seconds while connected (to be tuned for battery life).
5. **No interpretation in the app.** The patient app shows readings as measured. It never labels them normal or abnormal, and readings **can never cancel a red flag** raised by the symptoms (AI workstream proposal).

## Security
- **LE Secure Connections pairing with bonding**: characteristics require an encrypted link, so a stranger's phone can't read the patient's vitals.
- The keychain stores **no personal data**: no name, no patient ID. Linking a device to a patient happens in the backend (Mark's device registry).
- Firmware updates only over a cable during the project (no over-the-air updates, which would need signing).

## Open questions
1. Mark: what does the device registry store (Bluetooth address? serial number?), and how does the app register a newly paired keychain?
2. Ahmed: should the app send the latest readings with the emergency case to the Safety Gateway, and in which format (the AI proposal's `vitals` object)?
3. Fadi: does the doctor app's live-vitals screen get readings through the backend in real time during a consultation?
4. Clinical reviewer: wording of the prototype notice.
