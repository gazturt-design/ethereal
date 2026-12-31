# Ethereal — iOS IPA (not a website)

Ethereal is distributed as a **signed IPA**. Users install Ethereal + a mobileconfig. The app is the signer surface.

## Product rules

1. Ethereal itself is **always pre-signed** with a valid certificate so it stays installable.
2. When the active cert rotates, **re-sign Ethereal** and ship a new IPA.
3. Signing other apps: prefer **longest-lived** certificates, optionally optimized for the user’s device.
4. Every successful sign can emit a **mobileconfig** alongside the signed IPA.

## What this folder is

SwiftUI app **scaffold** (UI + service design). It is **not** a finished installable `.ipa`.

| Piece | Status |
|-------|--------|
| App shell + dark UI | Source present |
| IPA pick / options / progress | Source present |
| Real certificate pool | Not implemented |
| Real IPA signing | Not implemented (needs worker or privileged device path) |
| Mobileconfig builder | Not implemented |
| Xcode project / signing | You build on a Mac |

## Why it can’t be a finished IPA from here

- Producing an installable IPA requires Xcode (or equivalent), a provisioning profile, and a certificate + private key.
- On-device signing of *other* IPAs is blocked on stock iOS without special paths (TrollStore-style, or a server that signs for you).
- This environment has no Apple signing identity and cannot emit a valid signed binary.

## Recommended architecture

```
User installs Ethereal.ipa (always kept signed by you)
        |
        v
User picks unsigned IPA inside Ethereal
        |
        v
Ethereal → your signing API
        |   • pick longest-lived valid cert
        |   • run zsign / custom signer
        |   • build mobileconfig
        v
Return signed IPA + mobileconfig → Share Sheet
```

Keep a process: when certs die, re-sign **Ethereal** first so the tool never goes dark.

## Build path (on your Mac)

1. Create a new iOS App project in Xcode (SwiftUI).
2. Drop the files under `Ethereal/Sources/` into the target.
3. Add a document picker for `.ipa` (UTType for `com.apple.itunes.ipa` / `.ipa`).
4. Point `SignerService.sign()` at your backend.
5. Archive → export IPA with your distribution method (Ad Hoc / Enterprise / Dev).
6. Host the IPA + mobileconfig for install (itms-services, AltStore, TrollStore, etc.).
