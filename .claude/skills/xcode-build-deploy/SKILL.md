---
name: xcode-build-deploy
description: Build, archive, and deploy SkatteHacker 2025 to TestFlight. Use when the user wants to build, test, archive, upload, or push to TestFlight. Handles build numbering, archiving, export, and upload via App Store Connect API.
---

# Xcode Build & Deploy for SkatteHacker 2025

## Project Details
- **Scheme:** SkatteHacker2025
- **Bundle ID:** dk.skattehacker.app
- **Platforms:** iOS 17+, macOS 14+
- **API Key:** ~/private_keys/AuthKey_TY739G8578.p8
- **Key ID:** TY739G8578
- **Issuer ID:** 69a6de72-2c50-47e3-e053-5b8c7c11a4d1

## Build Steps

### 1. Bump build number
```bash
cd /Users/michaelhejmadi/Projekter/SKAT/SkatteHacker2025
xcrun agvtool new-version <NEXT_NUMBER>
```

### 2. Build for testing
```bash
xcodebuild -scheme SkatteHacker2025 -destination 'generic/platform=iOS' build 2>&1 | grep -E "(error:|BUILD)"
```

### 3. Archive for release
```bash
xcodebuild -scheme SkatteHacker2025 -sdk iphoneos -configuration Release \
  -archivePath ./build/SkatteHacker2025.xcarchive archive 2>&1 | grep -E "(error:|ARCHIVE)"
```

### 4. Upload to TestFlight
```bash
xcodebuild -exportArchive \
  -archivePath ./build/SkatteHacker2025.xcarchive \
  -exportPath ./build/export \
  -exportOptionsPlist ./build/ExportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath ~/private_keys/AuthKey_TY739G8578.p8 \
  -authenticationKeyID TY739G8578 \
  -authenticationKeyIssuerID 69a6de72-2c50-47e3-e053-5b8c7c11a4d1 2>&1 | tail -10
```

### 5. After upload
- Navigate to App Store Connect TestFlight in browser
- Handle "Missing Compliance" -> select "None of the algorithms"
- Add test description
- Verify Internal Testers group (2 testers) is attached

### 6. Git commit & push
Always commit and push to GitHub before deploying.
