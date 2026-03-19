---
name: tax-rules-checker
description: Validate Danish 2025 tax calculations against official Skatteministeriet rules. Use when tax calculation code changes, when rates need verification, or when the user asks about tax rules. Acts as a domain expert that prevents incorrect tax calculations.
---

# Danish Tax Rules Checker 2025

## Purpose
Verify that all tax calculations in TaxCalculator.swift match official 2025 rates from Skatteministeriet (skm.dk).

## Official 2025 Rates (Sources: skm.dk, PwC, skat.dk)

### Indkomstskat
| Parameter | Vaerdi 2025 | Kilde |
|---|---|---|
| AM-bidrag | 8,00% | PSL |
| Bundskat | 12,01% | SKM tidsserie |
| Topskat | 15,00% over 611.800 kr | SKM |
| Personfradrag (over 18) | 51.600 kr | SKM |
| Skatteloft | 52,07% (ekskl. kirkeskat+AM) | SKM |
| Gns. kommuneskat | 25,068% | SKM |
| Gns. kirkeskat | 0,642% | SKM |

### Fradrag
| Parameter | Vaerdi 2025 |
|---|---|
| Beskaeftigelsesfradrag | 12,30% max 55.600 kr |
| Jobfradrag | 4,50% over 224.500 kr, max 2.900 kr |
| Max fagforening | 7.000 kr |
| Max A-kasse | 6.000 kr |
| Max gavefradrag | 19.000 kr |
| Bundgr. loenmodtagerudg. | 7.300 kr |

### Aktieindkomst
| Parameter | Vaerdi 2025 |
|---|---|
| Lav sats | 27% op til 63.300 kr |
| Hoej sats | 42% over 63.300 kr |

### Ejendomsvaerdiskat
| Parameter | Vaerdi 2025 |
|---|---|
| Lav sats | 0,51% af foerste 9,2 mio |
| Hoej sats | 1,14% over 9,2 mio |

## Validation Checklist
When reviewing TaxCalculator.swift:
1. Check all static constants match the table above
2. Verify bundskat grundlag = personlig indkomst + pos. kapitalindkomst - personfradrag
3. Verify topskat grundlag = personlig indkomst + pos. kapital over 51.000 - 611.800
4. Verify skatteloft uses MARGINAL rate (not average)
5. Verify jobfradrag has 224.500 kr threshold
6. Verify beskaeftigelsesfradrag uses gross AM-pligtig income
7. Verify no double-counting of udbytteskat

## IMPORTANT: 2026 Changes
From 2026 the system changes to mellemskat/topskat/toptopskat. These rules are ONLY for 2025.
