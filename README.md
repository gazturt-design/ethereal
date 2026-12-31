# Ethereal

**iOS IPA signer** — distributed as a signed IPA.

Users install Ethereal + a mobileconfig. Inside the app they select an unsigned IPA; Ethereal prefers long-lived certificates, signs, and returns the signed IPA plus a matching mobileconfig.

Ethereal itself is kept **pre-signed** so the tool always stays installable when certificates rotate.

## Status

This repo contains the **SwiftUI app scaffold** (UI + signing service design). It is not a finished installable `.ipa`.

| Piece | Status |
|-------|--------|
| App shell + dark UI | Done |
| IPA pick / options / progress UI | Done |
| Certificate pool ranking | Design only |
| Real IPA signing | Needs backend or privileged device path |
| Mobileconfig builder | Not implemented |
| Xcode project | Create on your Mac |

## Layout

```
ios/Ethereal/Sources/
  EtherealApp.swift
  RootView.swift
  SignerService.swift
ios/README.md
```

## Architecture

```
User installs Ethereal.ipa (you keep it signed)
        |
        v
Pick unsigned IPA in Ethereal
        |
        v
Signing API / worker
  • rank certs by remaining lifetime
  • zsign (or equivalent) + profile
  • generate mobileconfig
        |
        v
Share signed IPA + mobileconfig
```

## Build (Mac + Xcode)

1. New iOS App (SwiftUI) in Xcode  
2. Add the three Swift files under `ios/Ethereal/Sources/`  
3. Wire `UIDocumentPicker` for `.ipa`  
4. Point `SignerService.sign()` at your signing worker  
5. Archive and export IPA; re-sign Ethereal whenever certs rotate  

## License

All rights reserved until you set one.
