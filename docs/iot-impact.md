# IoT / Device Impact (foresight — not implemented)

The Flutter app now requires login. Data paths are UNCHANGED:
`cat_feeder/feeder_control/feed_now`, `cat_feeder/schedules/{id}`, `cat_feeder/history/{id}`.

## Current rules (Option A)
Reads are open; writes require `auth != null`. The physical feeder keeps reading
without changes. If the device also WRITES (e.g. history), it must authenticate.

## Option B — fully locked
Set `.read` to `auth != null`. Then the device must authenticate:
- Give the device a dedicated Firebase account (anonymous or email/pass).
- Or mint a custom token via a trusted gateway (e.g. Raspberry Pi).

## Future per-device data model (out of scope)
If moving to `devices/{deviceId}/...`, the firmware must (1) read/write the new
path and (2) authenticate to satisfy locked rules. Maintain a `users/{uid}/devices`
mapping for access.
