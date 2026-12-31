# Ethereal

**IPA signer** — website (PWA) + on-device SwiftUI scaffold.

## Website (recommended entry)

Open the site in **Safari on iPhone** → Share → **Add to Home Screen** → launch Ethereal from the Home Screen.

Inside the standalone app the user can:

- Select any unsigned IPA
- Prefer the longest-lived certificate available
- Upload community certificates (`.p12` + `.mobileprovision`)
- Trigger sign (wires to worker / companion app)

Source: [`web/`](web/)

## Certificates

| Source | Typical lifetime | Notes |
|--------|------------------|--------|
| Paid Apple Developer | up to 365 days | Longest stable option; UDID-registered |
| Free Apple ID | 7 days | 3 apps max |
| Community / shared enterprise | until revoke | Convenient, unpredictable |

Ethereal ranks by remaining lifetime and always accepts user-uploaded community certs.

## iOS app scaffold

SwiftUI shell under [`ios/Ethereal/Sources/`](ios/Ethereal/Sources/). Pair with a zsign worker or privileged path for real signing. Keep Ethereal itself pre-signed so the tool stays installable when certs rotate.

## License

All rights reserved until you set one.
