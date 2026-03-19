---
name: pdf-parser-expert
description: Expert on parsing Danish Skatteoplysninger PDFs. Use when improving PDF extraction, debugging parse failures, handling new PDF formats, or when the user mentions PDF parsing issues. Knows Danish number formatting, SKAT document structure, and all rubrik codes.
---

# PDF Parser Expert for Skatteoplysninger

## Danish Number Formats
- Thousands separator: period (450.000)
- Decimal separator: comma (450.000,00)
- Negative: leading minus (-1.234) OR trailing minus (1.234-)
- Currency: "kr.", "kr", "DKK"

## SKAT Document Structure
Skatteoplysninger PDFs from skat.dk typically contain:
1. Header with CPR and year
2. Sections grouped by income type
3. Each line: rubrik number + description + amount
4. Sometimes amounts on separate lines from descriptions

## Rubrik Mapping (Key Fields)
- 11-19: Indkomst (loen, honorar, personalegoder, virksomhed)
- 20-29: Pension & overfoersler (folkepension, ATP, dagpenge, SU)
- 30-39: Kapitalindkomst (renter, aktier, ejendom)
- 40-49: Renteudgifter & kapitalfradrag
- 50-59: Ligningsmaessige fradrag (befordring, fagforening, a-kasse)
- 60-69: Ejendom & skat (ejendomsvaerdiskat, udbytteskat)

## Common Parsing Pitfalls
1. **Pick LAST number** on a line (amounts are right-aligned), not largest
2. **Handle amounts < 100 kr** (small interest, dividends)
3. **Trailing minus** for negative amounts (Danish convention)
4. **Max caps in descriptions** - "kontingent (max 6.000) 4.200" should extract 4.200
5. **Multi-line fields** - rubrik number on one line, amount on next
6. **Table layouts** vary between PDF export methods (print vs download)

## 3-Pass Extraction Strategy
1. **Pass 1:** Direct rubrik-number matching (high confidence)
2. **Pass 2:** Label-based pattern matching (medium confidence)
3. **Pass 3:** Metadata extraction (kommune, CPR presence, arbejdsgivere)
