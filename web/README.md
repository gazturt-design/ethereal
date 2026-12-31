# Ethereal Web (PWA)

Safari → Share → Add to Home Screen → open Ethereal as a standalone app.

## Flow

1. User opens the site in Safari on iPhone.
2. Follows the on-screen steps to Add to Home Screen.
3. Launches Ethereal from the Home Screen (standalone mode).
4. Selects an unsigned IPA.
5. Uses ranked certificates (prefer longest-lived) or uploads community `.p12` + `.mobileprovision`.
6. Signs (demo UI; production wires to zsign worker or the companion on-device Ethereal IPA in `/ios`).

## Certificates

- **Longest reliable**: paid Apple Developer Program certificate + device-registered profile (up to ~365 days).
- **Community / shared**: convenient, lifetime until Apple revocation.
- Users can upload their own community certificates directly in the app.

## Deploy

Serve the `web/` folder over HTTPS (required for PWA / standalone). GitHub Pages, Cloudflare Pages, or any static host works.

```bash
# example local
npx serve web
```

Icons: place `icon-180.png`, `icon-192.png`, `icon-512.png` under `web/icons/`.
