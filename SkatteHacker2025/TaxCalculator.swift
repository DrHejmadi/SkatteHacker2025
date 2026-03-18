import Foundation

/// Dansk skatteberegning for indkomståret 2025
/// Baseret på gældende satser og regler fra Skatteministeriet
struct TaxCalculator {

    // MARK: - 2025 Satser

    /// AM-bidrag: 8%
    static let amBidragPct = 0.08

    /// Personfradrag 2025 (for personer over 18)
    static let personfradrag: Double = 49_700

    /// Bundskat 2025
    static let bundskattePct = 0.1209

    /// Topskat 2025
    static let topskattePct = 0.15

    /// Topskattegrænse 2025 (personlig indkomst efter AM-bidrag)
    static let topskatGraense: Double = 588_900

    /// Beskæftigelsesfradrag: 10.65% af lønindkomst, max 45.100 kr
    static let beskaeftigelsesfradragPct = 0.1065
    static let beskaeftigelsesfradragMax: Double = 45_100

    /// Jobfradrag: 4.5% af arbejdsindkomst, max 2.900 kr (2025 estimate)
    static let jobfradragPct = 0.045
    static let jobfradragMax: Double = 2_900

    /// Skatteloft 2025 (samlet skat af personlig indkomst ekskl. kirkeskat)
    static let skatteloft = 0.5207

    /// Negativ kapitalindkomst – fradragsværdi ca. 25.6% op til 50.000 (100.000 for par)
    /// Over grænsen: ca. 33.6%
    static let negativKapitalGraense: Double = 50_000

    // MARK: - Beregning

    struct TaxResult {
        let amBidrag: Double
        let personligIndkomstEfterAM: Double
        let skattepligtigIndkomst: Double
        let beskaeftigelsesfradrag: Double
        let jobfradrag: Double

        let bundskat: Double
        let topskat: Double
        let kommuneskat: Double
        let kirkeskat: Double

        let samletBeregnetSkat: Double
        let betaltSkat: Double

        /// Positivt = penge tilbage. Negativt = restskat.
        let resultat: Double

        let erGroen: Bool
    }

    static func beregn(data: TaxData) -> TaxResult {
        // 1. AM-bidrag
        let amBidrag = data.felt16_amBidrag > 0
            ? data.felt16_amBidrag
            : data.totalLoenindkomst * amBidragPct

        // 2. Personlig indkomst efter AM-bidrag
        let personligIndkomstEfterAM = data.totalLoenindkomst - amBidrag

        // 3. Beskæftigelsesfradrag
        let beskaeftigelsesfradrag = data.felt55_beskaeftigelsesfradrag > 0
            ? data.felt55_beskaeftigelsesfradrag
            : min(data.felt11_loenindkomst * beskaeftigelsesfradragPct, beskaeftigelsesfradragMax)

        // 4. Jobfradrag
        let jobfradrag = data.felt56_jobfradrag > 0
            ? data.felt56_jobfradrag
            : min(data.felt11_loenindkomst * jobfradragPct, jobfradragMax)

        // 5. Ligningsmæssige fradrag
        let ligningsmFradrag = data.totalFradrag + beskaeftigelsesfradrag + jobfradrag

        // 6. Skattepligtig indkomst
        let skattepligtigIndkomst = personligIndkomstEfterAM + data.nettoKapitalindkomst - ligningsmFradrag

        // 7. Bundskat
        let bundskattegrundlag = max(0, personligIndkomstEfterAM + max(0, data.nettoKapitalindkomst) - personfradrag)
        let bundskat = bundskattegrundlag * bundskattePct

        // 8. Topskat
        let topskatGrundlag = max(0, personligIndkomstEfterAM - topskatGraense)
        let topskat = topskatGrundlag * topskattePct

        // 9. Kommuneskat + sundhedsbidrag (indeholdt i kommuneskatten)
        let kommuneskatGrundlag = max(0, skattepligtigIndkomst - personfradrag)
        let kommuneskat = kommuneskatGrundlag * (data.kommuneskattePct / 100.0)

        // 10. Kirkeskat
        let kirkeskat = kommuneskatGrundlag * (data.kirkeskattePct / 100.0)

        // 11. Fradragsværdi af negativ kapitalindkomst
        // (allerede indregnet i skattepligtig indkomst via kommuneskat)

        // 12. Samlet skat
        let samletSkat = amBidrag + bundskat + topskat + kommuneskat + kirkeskat

        // 13. Skatteloft-check
        let skatPctUdenKirke = (bundskat + topskat + kommuneskat) / max(1, personligIndkomstEfterAM)
        var endeligSkat = samletSkat
        if skatPctUdenKirke > skatteloft {
            let reduktion = (skatPctUdenKirke - skatteloft) * personligIndkomstEfterAM
            endeligSkat -= reduktion
        }

        // 14. Resultat
        let betaltSkat = data.totalBetaltSkat
        let resultat = betaltSkat - endeligSkat

        return TaxResult(
            amBidrag: amBidrag,
            personligIndkomstEfterAM: personligIndkomstEfterAM,
            skattepligtigIndkomst: skattepligtigIndkomst,
            beskaeftigelsesfradrag: beskaeftigelsesfradrag,
            jobfradrag: jobfradrag,
            bundskat: bundskat,
            topskat: topskat,
            kommuneskat: kommuneskat,
            kirkeskat: kirkeskat,
            samletBeregnetSkat: endeligSkat,
            betaltSkat: betaltSkat,
            resultat: resultat,
            erGroen: resultat >= 0
        )
    }
}
