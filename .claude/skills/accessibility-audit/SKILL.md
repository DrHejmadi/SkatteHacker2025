---
name: accessibility-audit
description: Audit and fix accessibility issues in SwiftUI views. Use when the user asks about accessibility, VoiceOver, Dynamic Type, or when reviewing UI code. Tax apps must be accessible to all users including elderly and visually impaired.
---

# Accessibility Audit for SkatteHacker 2025

## Why This Matters
Tax apps are used by people of all ages and abilities. Danish tax documents affect everyone. Poor accessibility excludes users and violates Apple's guidelines.

## SwiftUI Accessibility Checklist

### VoiceOver
- All amounts must have `.accessibilityLabel` with currency ("45.100 kroner")
- Color-coded results (green/red) MUST also have text labels ("Penge tilbage" / "Restskat")
- Group related elements with `.accessibilityElement(children: .combine)`
- Tab navigation order should follow visual layout

### Dynamic Type
- Use `.font(.headline)` etc. instead of fixed sizes
- Test with largest accessibility text size
- Ensure ScrollView wraps content that might overflow

### Color Contrast
- Green/red results must meet WCAG AA (4.5:1 contrast ratio)
- Don't rely solely on color to convey information
- Test with "Increase Contrast" accessibility setting

### Key Areas to Audit
1. `ResultBanner` - The green/red result banner
2. `AnalyseView` - All the financial rows with amounts
3. `TaxBreakdownView` - Tax rate tables
4. PDF import buttons and drop zones

## Quick Fixes
```swift
// Bad
Text(amount).foregroundColor(.green)

// Good
Text(amount)
    .foregroundColor(.green)
    .accessibilityLabel("Du faar \(amount) kroner tilbage")
```
