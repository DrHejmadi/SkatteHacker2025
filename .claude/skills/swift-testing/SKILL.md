---
name: swift-testing
description: Generate and run Swift Testing unit tests for the SkatteHacker 2025 app. Use when writing tests, when code changes need verification, when tax calculations need validation, or when the user says "test". Covers TaxCalculator, PDFParser, DanishNumberFormatter, and TaxData. Uses modern Swift Testing framework (@Test, #expect) not XCTest.
---

# Swift Testing for SkatteHacker 2025

## When to Use
- User asks to write, run, or fix tests
- After any change to TaxCalculator.swift, PDFParser.swift, or DanishNumberFormatter.swift
- When validating tax calculation correctness

## Instructions

1. Use the **Swift Testing** framework (import Testing), NOT XCTest
2. Use `@Test` attribute and `#expect()` macro
3. Structure tests by module:
   - `TaxCalculatorTests`: Verify all tax rates, thresholds, and formulas
   - `DanishNumberFormatterTests`: Test "450.000,00" -> 450000.0, trailing minus, edge cases
   - `PDFParserTests`: Test field extraction from sample text
   - `TaxDataTests`: Test computed properties

## Key Test Cases for Tax Calculator (2025 rates)
- Personfradrag: 51.600 kr
- Bundskat: 12,01% of (personlig indkomst + pos. kapital - personfradrag)
- Topskat: 15% of income over 611.800 kr
- AM-bidrag: 8% of AM-pligtig indkomst
- Beskaeftigelsesfradrag: 12,30% max 55.600 kr
- Jobfradrag: 4,50% of income over 224.500 kr, max 2.900 kr
- Skatteloft: marginal rate capped at 52,07%
- Aktieskat: 27% up to 63.300 kr, 42% above

## Example Test
```swift
import Testing
@testable import SkatteHacker2025

@Test func testAMBidrag() {
    var data = TaxData()
    data.rubrik11_loenindkomst = 500_000
    let result = TaxCalculator.beregn(data: data)
    #expect(result.amBidrag == 40_000) // 8% of 500.000
}

@Test func testPersonfradrag2025() {
    #expect(TaxCalculator.personfradrag == 51_600)
}
```

## Run Tests
```bash
xcodebuild test -scheme SkatteHacker2025 -destination 'platform=iOS Simulator,name=iPhone 16'
```
