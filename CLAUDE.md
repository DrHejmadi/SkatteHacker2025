# SkatteHacker 2025

Dansk skatteberegner-app for iOS og macOS. Parser Skatteoplysninger-PDF fra skat.dk og estimerer aarsresultat (groen/roed).

## Tech Stack
- SwiftUI multiplatform (iOS 17+, macOS 14+)
- PDFKit for PDF-parsing
- Ingen eksterne dependencies
- Bundle ID: dk.skattehacker.app

## Vigtige filer
- `TaxCalculator.swift` - Skatteberegningsmotor med officielle 2025-satser
- `PDFParser.swift` - 3-pass PDF-parser for Skatteoplysninger
- `TaxData.swift` - Datamodel med 70+ rubrikker
- `DanishNumberFormatter.swift` - Dansk talformat (450.000,00)
- `ContentView.swift` - Hoved-UI med AnalyseView og ResultBanner

## Skattesatser 2025 (officielle fra Skatteministeriet)
- Personfradrag: 51.600 kr
- Bundskat: 12,01%
- Topskat: 15% over 611.800 kr
- AM-bidrag: 8%
- Skatteloft: 52,07% (marginal, ekskl. kirkeskat+AM)
- Beskaeftigelsesfradrag: 12,30% max 55.600 kr
- Jobfradrag: 4,50% over 224.500 kr, max 2.900 kr
- Aktieskat: 27%/42% graense 63.300 kr

## Build & Deploy
Se skill: `/xcode-build-deploy`

## Regler
- Alle data behandles LOKALT - ingen netvaerkskald
- CPR-numre maa ALDRIG logges eller gemmes
- Brug altid officielle 2025-satser fra Skatteministeriet
- Test skatteberegninger mod kendte eksempler
