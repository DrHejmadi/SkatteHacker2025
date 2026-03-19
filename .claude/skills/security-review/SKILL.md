---
name: security-review
description: Review security of the app handling sensitive Danish tax data. Use when reviewing code for security issues, when handling CPR numbers, financial data storage, or privacy concerns. Tax data is highly sensitive PII.
---

# Security Review for SkatteHacker 2025

## Threat Model
This app handles:
- Danish CPR numbers (equivalent to SSN)
- Income amounts, tax payments, employer data
- Bank interest, mortgage details, asset information

## Security Checklist

### Data at Rest
- [ ] NO sensitive data in UserDefaults
- [ ] NO plaintext CPR numbers stored anywhere
- [ ] Use Keychain for any persisted financial data
- [ ] Clear temporary PDF files after parsing
- [ ] Enable Data Protection (NSFileProtectionComplete)

### Data in Transit
- [ ] App processes everything LOCALLY - no network calls
- [ ] No analytics that could leak financial data
- [ ] No crash reporting that includes user data

### Memory
- [ ] Clear parsed tax data from memory when app backgrounds
- [ ] Don't cache sensitive text in clipboard history
- [ ] Avoid logging financial amounts to console in Release builds

### App Transport Security
- [ ] ATS enabled (no HTTP exceptions needed - app is offline)
- [ ] No WebViews loading external content

### Privacy
- [ ] Info.plist declares why PDF access is needed
- [ ] No camera/microphone/location access requested
- [ ] Privacy manifest (PrivacyInfo.xcprivacy) if needed

## Code Patterns to Flag
```swift
// BAD - never log financial data
print("Income: \(data.rubrik11_loenindkomst)")

// BAD - never store in UserDefaults
UserDefaults.standard.set(taxData, forKey: "lastTax")

// GOOD - process in memory, discard
let result = TaxCalculator.beregn(data: parsedData)
// parsedData goes out of scope
```
