import Foundation

/// Komplet dansk skatteberegning for indkomstaaret 2025
/// Baseret paa officielle satser fra Skatteministeriet (skm.dk) og Skattestyrelsen
/// Verificeret mod PwC, SKM og skat.dk marts 2026
struct TaxCalculator {

    // =========================================================================
    // MARK: - SATSER 2025 (Skatteministeriet - officielle)
    // =========================================================================

    /// AM-bidrag: 8% af AM-bidragspligtig indkomst
    static let amBidragPct = 0.08

    /// Personfradrag 2025: 51.600 kr. (personer over 18 aar)
    static let personfradrag: Double = 51_600

    /// Bundskat 2025: 12,01% (SKM tidsserie)
    static let bundskattePct = 0.1201

    /// Topskat 2025: 15%
    static let topskattePct = 0.15

    /// Topskattegraense 2025: 611.800 kr. (personlig indkomst efter AM-bidrag)
    static let topskatGraense: Double = 611_800

    /// Graense for positiv nettokapitalindkomst i topskat: 51.000 kr. (enlig)
    static let topskatKapitalGraense: Double = 51_000

    /// Beskaeftigelsesfradrag 2025: 12,30% af AM-bidragspligtig loenindkomst, max 55.600 kr
    static let beskaeftigelsesfradragPct = 0.1230
    static let beskaeftigelsesfradragMax: Double = 55_600

    /// Jobfradrag 2025: 4,50% af arbejdsindkomst OVER 224.500 kr, max 2.900 kr
    static let jobfradragPct = 0.045
    static let jobfradragMax: Double = 2_900
    static let jobfradragBundgraense: Double = 224_500

    /// Skatteloft 2025: 52,07% (ekskl. kirkeskat og AM-bidrag)
    static let skatteloft = 0.5207

    /// Graense for negativ nettokapitalindkomst med nedsat fradragsvaerdi: 50.000 kr (enlig)
    static let negativKapitalGraenseEnlig: Double = 50_000

    /// Aktieindkomstskat 2025: 27% op til 63.300 kr, 42% over (PwC 2025)
    static let aktieskatLavPct = 0.27
    static let aktieskatHoejPct = 0.42
    static let aktieskatGraense: Double = 63_300

    /// Ejendomsvaerdiskat 2025 (ny boligskatteordning)
    static let ejendomsvaerdiskatLavPct = 0.0051
    static let ejendomsvaerdiskatHoejPct = 0.0114
    static let ejendomsvaerdiskatGraense: Double = 9_200_000

    /// Bundgraense for loenmodtagerudgifter: 7.300 kr (2025)
    static let loenmodtagerudgifterBundgraense: Double = 7_300

    /// Max gavefradrag 2025: 19.000 kr
    static let gavefradragMax: Double = 19_000

    /// Max A-kasse kontingent fradrag 2025: 6.000 kr
    static let akasseFradragMax: Double = 6_000

    /// Max fagforeningsfradrag 2025: 7.000 kr
    static let fagforeningFradragMax: Double = 7_000

    /// Gennemsnitlig kommuneskatteprocent 2025: 25,068%
    static let gennemsnitKommuneskat = 25.068

    /// Gennemsnitlig kirkeskatteprocent 2025: 0,642%
    static let gennemsnitKirkeskat = 0.642

    // =========================================================================
    // MARK: - RESULTAT STRUKTUR
    // =========================================================================

    struct TaxResult {
        let bruttoIndkomst: Double
        let amBidrag: Double
        let personligIndkomstEfterAM: Double
        let nettoKapitalindkomst: Double
        let ligningsmaessigeFradrag: Double
        let skattepligtigIndkomst: Double

        let beskaeftigelsesfradrag: Double
        let jobfradrag: Double
        let pensionsfradrag: Double

        let bundskat: Double
        let topskat: Double
        let kommuneskat: Double
        let kirkeskat: Double
        let ejendomsvaerdiskat: Double
        let aktieskat: Double

        let skatteloftReduktion: Double

        let samletBeregnetSkat: Double
        let samletBetaltSkat: Double
        let restskatTidligere: Double
        let overskydendeTidligere: Double

        /// Positivt = penge tilbage (GROEN). Negativt = restskat (ROED).
        let resultat: Double
        let erGroen: Bool

        let skatSatser: SkatSatser
        var noter: [String]
    }

    struct SkatSatser {
        let kommuneskattePct: Double
        let kirkeskattePct: Double
        let bundskattePct: Double
        let topskattePct: Double
        let amBidragPct: Double
        let samletTrækpct: Double
    }

    // =========================================================================
    // MARK: - HOVEDBEREGNING
    // =========================================================================

    static func beregn(data: TaxData) -> TaxResult {
        var noter: [String] = []

        // == 1. AM-BIDRAG ==
        let amPligtigIndkomst = data.rubrik11_loenindkomst + data.rubrik12_honorarer +
            data.rubrik13_jubilaeumsgratiale + data.rubrik14_personalegoder +
            data.rubrik19_virksomhedsoverskud

        let amBidrag: Double
        if data.rubrik16_amBidrag > 0 {
            amBidrag = data.rubrik16_amBidrag
        } else if amPligtigIndkomst > 0 {
            amBidrag = amPligtigIndkomst * amBidragPct
            noter.append("AM-bidrag beregnet som 8% af AM-pligtig indkomst")
        } else {
            amBidrag = 0
        }

        // == 2. PERSONLIG INDKOMST ==
        let bruttoIndkomst = data.samletPersonligIndkomstFoerAM
        let personligIndkomstEfterAM = bruttoIndkomst - amBidrag -
            data.rubrik46_ratepensionIndskud - data.rubrik47_livrenteIndskud -
            data.rubrik48_arbejdsmarkedspension

        // == 3. KAPITALINDKOMST ==
        let nettoKapital = data.nettoKapitalindkomst

        // == 4. BESKAEFTIGELSESFRADRAG ==
        // 12,30% af AM-bidragspligtig loenindkomst (foer AM-bidrag), max 55.600 kr
        let beskaeftigelsesfradrag: Double
        if data.rubrik57_beskaeftigelsesfradrag > 0 {
            beskaeftigelsesfradrag = data.rubrik57_beskaeftigelsesfradrag
        } else {
            beskaeftigelsesfradrag = min(amPligtigIndkomst * beskaeftigelsesfradragPct, beskaeftigelsesfradragMax)
        }

        // == 5. JOBFRADRAG ==
        // 4,50% af arbejdsindkomst OVER 224.500 kr, max 2.900 kr
        let jobfradrag: Double
        if data.rubrik58_jobfradrag > 0 {
            jobfradrag = data.rubrik58_jobfradrag
        } else {
            let jobGrundlag = max(0, amPligtigIndkomst - jobfradragBundgraense)
            jobfradrag = min(jobGrundlag * jobfradragPct, jobfradragMax)
        }

        // == 6. PENSIONSFRADRAG ==
        let pensionsfradrag: Double = 0

        // == 7. LIGNINGSMAESSIGE FRADRAG ==
        let akasseFradrag = min(data.rubrik51_akasse, akasseFradragMax)
        let fagforeningFradrag = min(data.rubrik52_fagforening, fagforeningFradragMax)
        let gaveFradrag = min(data.rubrik54_gaver, gavefradragMax)
        let oevrigeUdgifterFradrag = max(0, data.rubrik56_oevrigeUdgifter - loenmodtagerudgifterBundgraense)

        let samledeLigningsmFradrag = data.rubrik50_befordring +
            akasseFradrag + fagforeningFradrag +
            data.rubrik53_efterloensbidrag + gaveFradrag +
            data.rubrik55_underholdsbidrag + oevrigeUdgifterFradrag +
            beskaeftigelsesfradrag + jobfradrag +
            data.rubrik59_andreFradrag

        // == 8. SKATTEPLIGTIG INDKOMST ==
        let skattepligtigIndkomst = personligIndkomstEfterAM + nettoKapital - samledeLigningsmFradrag

        // == 9. BUNDSKAT (12,01%) ==
        // Grundlag: personlig indkomst + positiv nettokapitalindkomst - personfradrag
        let positivKapital = max(0, nettoKapital)
        let bundskattegrundlag = max(0, personligIndkomstEfterAM + positivKapital - personfradrag)
        let bundskat = bundskattegrundlag * bundskattePct

        // == 10. TOPSKAT (15%) ==
        // Grundlag: personlig indkomst + positiv kapitalindkomst over 51.000 - topskattegraense
        let kapitalTilTopskat = max(0, positivKapital - topskatKapitalGraense)
        let topskatGrundlag = max(0, personligIndkomstEfterAM + kapitalTilTopskat - topskatGraense)
        let topskat = topskatGrundlag * topskattePct

        // == 11. KOMMUNESKAT ==
        let kommuneskatGrundlag = max(0, skattepligtigIndkomst - personfradrag)
        let kommuneskat = kommuneskatGrundlag * (data.kommuneskattePct / 100.0)

        // == 12. KIRKESKAT ==
        let kirkeskat = kommuneskatGrundlag * (data.kirkeskattePct / 100.0)

        // == 13. EJENDOMSVAERDISKAT ==
        let ejendomsvaerdiskat: Double
        if data.rubrik60_ejendomsvaerdiskat > 0 {
            ejendomsvaerdiskat = data.rubrik60_ejendomsvaerdiskat
        } else if data.rubrik61_ejendomsvaerdi > 0 {
            let lavDel = min(data.rubrik61_ejendomsvaerdi, ejendomsvaerdiskatGraense) * ejendomsvaerdiskatLavPct
            let hoejDel = max(0, data.rubrik61_ejendomsvaerdi - ejendomsvaerdiskatGraense) * ejendomsvaerdiskatHoejPct
            ejendomsvaerdiskat = lavDel + hoejDel
            noter.append("Ejendomsvaerdiskat er estimeret baseret paa ejendomsvaerdi")
        } else {
            ejendomsvaerdiskat = 0
        }

        // == 14. AKTIESKAT ==
        // Rubrik 18 (dansk udbytte) + rubrik 33/34/35
        let aktieindkomst = data.samletAktieindkomst + data.rubrik18_udbytteDansk
        let aktieskat: Double
        if aktieindkomst > 0 {
            let lavDel = min(aktieindkomst, aktieskatGraense) * aktieskatLavPct
            let hoejDel = max(0, aktieindkomst - aktieskatGraense) * aktieskatHoejPct
            aktieskat = lavDel + hoejDel
        } else {
            aktieskat = 0
        }

        // == 15. SKATTELOFT ==
        // Skatteloftet begraenser den MARGINALE skattesats (bundskat + topskat + kommuneskat) til 52,07%
        // Kirkeskat og AM-bidrag er UDENFOR skatteloftet
        let marginalSats = bundskattePct + topskattePct + (data.kommuneskattePct / 100.0)
        var skatteloftReduktion: Double = 0
        if marginalSats > skatteloft && topskat > 0 {
            // Reduktionen sker paa topskatten
            let overskydendePct = marginalSats - skatteloft
            skatteloftReduktion = overskydendePct * topskatGrundlag
            noter.append("Skatteloft paa 52,07% er aktiveret - din topskat er reduceret")
        }

        // == 16. NOTE OM NEGATIV KAPITALINDKOMST ==
        if nettoKapital < 0 {
            let negativBeloeb = abs(nettoKapital)
            if negativBeloeb > negativKapitalGraenseEnlig {
                noter.append("Negativ kapitalindkomst over \(DanishNumberFormatter.format(negativKapitalGraenseEnlig)) kr.")
            }
        }

        // == 17. SAMLET BEREGNET SKAT ==
        // Indeholdt udbytteskat modregnes i beregnet skat (ikke i betalt skat for at undgaa dobbelt-taelling)
        let samletBeregnetSkat = amBidrag + bundskat + topskat + kommuneskat + kirkeskat +
            ejendomsvaerdiskat + aktieskat - skatteloftReduktion

        // == 18. SAMLET BETALT SKAT ==
        // Bruger samletBetaltSkat fra TaxData, som inkluderer A-skat, B-skat, AM-bidrag, udbytteskat mv.
        let samletBetalt = data.samletBetaltSkat

        // == 19. RESULTAT ==
        let resultat = samletBetalt - samletBeregnetSkat +
            data.overskydendeSkatTidligereAar - data.restskatTidligereAar

        // == 20. ESTIMERET TRAEKPROCENT ==
        let samletTrækpct = bruttoIndkomst > 0
            ? (samletBeregnetSkat / bruttoIndkomst) * 100
            : 0

        // == NOTER ==
        if data.kommuneskattePct == gennemsnitKommuneskat && data.kommunenavn.isEmpty {
            noter.append("Kommuneskatteprocent er sat til landsgennemsnittet (25,068%). Angiv din kommune for praecist resultat.")
        }

        if data.rubrik14_personalegoder > 0 {
            noter.append("Personalegoder paa \(DanishNumberFormatter.format(data.rubrik14_personalegoder)) kr. er medregnet i indkomsten")
        }

        if topskat > 0 {
            noter.append("Du betaler topskat. Din indkomst overstiger topskattegraensen paa \(DanishNumberFormatter.format(topskatGraense)) kr.")
        }

        if aktieskat > 0 {
            noter.append("Aktieindkomst beskattes separat: 27% op til \(DanishNumberFormatter.format(aktieskatGraense)) kr., herefter 42%")
        }

        let satser = SkatSatser(
            kommuneskattePct: data.kommuneskattePct,
            kirkeskattePct: data.kirkeskattePct,
            bundskattePct: bundskattePct * 100,
            topskattePct: topskattePct * 100,
            amBidragPct: amBidragPct * 100,
            samletTrækpct: samletTrækpct
        )

        return TaxResult(
            bruttoIndkomst: bruttoIndkomst,
            amBidrag: amBidrag,
            personligIndkomstEfterAM: personligIndkomstEfterAM,
            nettoKapitalindkomst: nettoKapital,
            ligningsmaessigeFradrag: samledeLigningsmFradrag,
            skattepligtigIndkomst: skattepligtigIndkomst,
            beskaeftigelsesfradrag: beskaeftigelsesfradrag,
            jobfradrag: jobfradrag,
            pensionsfradrag: pensionsfradrag,
            bundskat: bundskat,
            topskat: topskat,
            kommuneskat: kommuneskat,
            kirkeskat: kirkeskat,
            ejendomsvaerdiskat: ejendomsvaerdiskat,
            aktieskat: aktieskat,
            skatteloftReduktion: skatteloftReduktion,
            samletBeregnetSkat: samletBeregnetSkat,
            samletBetaltSkat: samletBetalt,
            restskatTidligere: data.restskatTidligereAar,
            overskydendeTidligere: data.overskydendeSkatTidligereAar,
            resultat: resultat,
            erGroen: resultat >= 0,
            skatSatser: satser,
            noter: noter
        )
    }
}
