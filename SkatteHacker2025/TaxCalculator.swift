import Foundation

/// Komplet dansk skatteberegning for indkomståret 2025
/// Baseret på gældende satser fra Skatteministeriet og skattelovgivningen
struct TaxCalculator {

    // =========================================================================
    // MARK: - SATSER 2025 (Skatteministeriet)
    // =========================================================================

    /// AM-bidrag: 8% af AM-bidragspligtig indkomst
    static let amBidragPct = 0.08

    /// Personfradrag 2025 (for personer over 18 år): 49.700 kr.
    static let personfradrag: Double = 49_700

    /// Bundskat 2025: 12,09%
    static let bundskattePct = 0.1209

    /// Topskat 2025: 15%
    static let topskattePct = 0.15

    /// Topskattegrænse 2025: 588.900 kr. (personlig indkomst + pos. nettokapitalindkomst over 51.000)
    static let topskatGraense: Double = 588_900

    /// Grænse for positiv nettokapitalindkomst i topskat: 51.000 kr. (enlig)
    static let topskatKapitalGraense: Double = 51_000

    /// Beskæftigelsesfradrag 2025: 10,65% af AM-bidragspligtig lønindkomst, max 45.100 kr
    static let beskaeftigelsesfradragPct = 0.1065
    static let beskaeftigelsesfradragMax: Double = 45_100

    /// Jobfradrag 2025: 4,50% af arbejdsindkomst, max 2.900 kr
    static let jobfradragPct = 0.045
    static let jobfradragMax: Double = 2_900

    /// Ekstra pensionsfradrag 2025: 12% af indbetalinger, max 77.900 kr (grundlag)
    static let pensionsfradragPct = 0.12
    static let pensionsfradragMaxGrundlag: Double = 77_900

    /// Skatteloft 2025: 52,07% (ekskl. kirkeskat)
    static let skatteloft = 0.5207

    /// Grænse for negativ nettokapitalindkomst med nedsat fradragsværdi: 50.000 kr (enlig)
    static let negativKapitalGraenseEnlig: Double = 50_000

    /// Nedsat fradragsværdi for negativ kapitalindkomst under grænsen: ca. 25,6%
    static let negativKapitalFradragsvaerdiLav = 0.256

    /// Fuld fradragsværdi for negativ kapitalindkomst over grænsen: ca. 33,6%
    static let negativKapitalFradragsvaerdiHoej = 0.336

    /// Aktieindkomstskat 2025: 27% op til 61.000 kr, 42% over
    static let aktieskatLavPct = 0.27
    static let aktieskatHoejPct = 0.42
    static let aktieskatGraense: Double = 61_000

    /// Ejendomsværdiskat 2025 (ny boligskatteordning)
    static let ejendomsvaerdiskatLavPct = 0.0051    // 0,51% af de første 9,2 mio
    static let ejendomsvaerdiskatHoejPct = 0.0114   // 1,14% af beløb over 9,2 mio
    static let ejendomsvaerdiskatGraense: Double = 9_200_000

    /// Bundgrænse for lønmodtagerudgifter: 7.000 kr (2025)
    static let loenmodtagerudgifterBundgraense: Double = 7_000

    /// Max gavefradrag 2025: 18.300 kr
    static let gavefradragMax: Double = 18_300

    /// Max A-kasse kontingent fradrag 2025: 6.000 kr
    static let akasseFradragMax: Double = 6_000

    /// Max fagforeningsfradrag 2025: 7.000 kr
    static let fagforeningFradragMax: Double = 7_000

    // =========================================================================
    // MARK: - RESULTAT STRUKTUR
    // =========================================================================

    struct TaxResult {
        // Indkomstopgørelse
        let bruttoIndkomst: Double
        let amBidrag: Double
        let personligIndkomstEfterAM: Double
        let nettoKapitalindkomst: Double
        let ligningsmaessigeFradrag: Double
        let skattepligtigIndkomst: Double

        // Beregnede fradrag
        let beskaeftigelsesfradrag: Double
        let jobfradrag: Double
        let pensionsfradrag: Double

        // Skatter
        let bundskat: Double
        let topskat: Double
        let kommuneskat: Double
        let kirkeskat: Double
        let ejendomsvaerdiskat: Double
        let aktieskat: Double

        // Skatteloft
        let skatteloftReduktion: Double

        // Samlet
        let samletBeregnetSkat: Double    // Alle skatter inkl. AM
        let samletBetaltSkat: Double      // Alt hvad der er betalt
        let restskatTidligere: Double     // Evt. restskat fra før
        let overskydendeTidligere: Double // Evt. tilbagebetaling fra før

        /// Positivt = penge tilbage (GRØN). Negativt = restskat (RØD).
        let resultat: Double
        let erGroen: Bool

        // Detaljer til breakdown
        let skatSatser: SkatSatser

        // Advarsler og noter
        var noter: [String]
    }

    struct SkatSatser {
        let kommuneskattePct: Double
        let kirkeskattePct: Double
        let bundskattePct: Double
        let topskattePct: Double
        let amBidragPct: Double
        let samletTrækpct: Double  // Skattekort-trækprocent (estimeret)
    }

    // =========================================================================
    // MARK: - HOVEDBEREGNING
    // =========================================================================

    static func beregn(data: TaxData) -> TaxResult {
        var noter: [String] = []

        // ── 1. AM-BIDRAG ──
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

        // ── 2. PERSONLIG INDKOMST ──
        let bruttoIndkomst = data.samletPersonligIndkomstFoerAM
        let personligIndkomstEfterAM = bruttoIndkomst - amBidrag -
            data.rubrik46_ratepensionIndskud - data.rubrik47_livrenteIndskud -
            data.rubrik48_arbejdsmarkedspension

        // ── 3. KAPITALINDKOMST ──
        let nettoKapital = data.nettoKapitalindkomst

        // ── 4. BESKÆFTIGELSESFRADRAG ──
        let beskaeftigelsesfradrag: Double
        if data.rubrik57_beskaeftigelsesfradrag > 0 {
            beskaeftigelsesfradrag = data.rubrik57_beskaeftigelsesfradrag
        } else {
            let grundlag = data.rubrik11_loenindkomst - amBidrag * (data.rubrik11_loenindkomst / max(1, amPligtigIndkomst))
            beskaeftigelsesfradrag = min(grundlag * beskaeftigelsesfradragPct, beskaeftigelsesfradragMax)
        }

        // ── 5. JOBFRADRAG ──
        let jobfradrag: Double
        if data.rubrik58_jobfradrag > 0 {
            jobfradrag = data.rubrik58_jobfradrag
        } else {
            jobfradrag = min(data.rubrik11_loenindkomst * jobfradragPct, jobfradragMax)
        }

        // ── 6. PENSIONSFRADRAG ──
        let pensionsfradrag: Double = 0 // Indgår allerede via fradrag i personlig indkomst

        // ── 7. LIGNINGSMÆSSIGE FRADRAG ──
        // A-kasse (max 6.000)
        let akasseFradrag = min(data.rubrik51_akasse, akasseFradragMax)

        // Fagforening (max 7.000)
        let fagforeningFradrag = min(data.rubrik52_fagforening, fagforeningFradragMax)

        // Gavefradrag (max 18.300)
        let gaveFradrag = min(data.rubrik54_gaver, gavefradragMax)

        // Øvrige lønmodtagerudgifter (over bundgrænse 7.000)
        let oevrigeUdgifterFradrag = max(0, data.rubrik56_oevrigeUdgifter - loenmodtagerudgifterBundgraense)

        let samledeLigningsmFradrag = data.rubrik50_befordring +
            akasseFradrag + fagforeningFradrag +
            data.rubrik53_efterloensbidrag + gaveFradrag +
            data.rubrik55_underholdsbidrag + oevrigeUdgifterFradrag +
            beskaeftigelsesfradrag + jobfradrag +
            data.rubrik59_andreFradrag

        // ── 8. SKATTEPLIGTIG INDKOMST ──
        let skattepligtigIndkomst = personligIndkomstEfterAM + nettoKapital - samledeLigningsmFradrag

        // ── 9. BUNDSKAT ──
        // Grundlag: personlig indkomst + positiv nettokapitalindkomst - personfradrag
        let positivKapital = max(0, nettoKapital)
        let bundskattegrundlag = max(0, personligIndkomstEfterAM + positivKapital - personfradrag)
        let bundskat = bundskattegrundlag * bundskattePct

        // ── 10. TOPSKAT ──
        // Grundlag: personlig indkomst + positiv kapitalindkomst over 51.000 - topskattegrænse
        let kapitalTilTopskat = max(0, positivKapital - topskatKapitalGraense)
        let topskatGrundlag = max(0, personligIndkomstEfterAM + kapitalTilTopskat - topskatGraense)
        let topskat = topskatGrundlag * topskattePct

        // ── 11. KOMMUNESKAT ──
        let kommuneskatGrundlag = max(0, skattepligtigIndkomst - personfradrag)
        let kommuneskat = kommuneskatGrundlag * (data.kommuneskattePct / 100.0)

        // ── 12. KIRKESKAT ──
        let kirkeskat = kommuneskatGrundlag * (data.kirkeskattePct / 100.0)

        // ── 13. EJENDOMSVÆRDISKAT ──
        let ejendomsvaerdiskat: Double
        if data.rubrik60_ejendomsvaerdiskat > 0 {
            ejendomsvaerdiskat = data.rubrik60_ejendomsvaerdiskat
        } else if data.rubrik61_ejendomsvaerdi > 0 {
            let lavDel = min(data.rubrik61_ejendomsvaerdi, ejendomsvaerdiskatGraense) * ejendomsvaerdiskatLavPct
            let hoejDel = max(0, data.rubrik61_ejendomsvaerdi - ejendomsvaerdiskatGraense) * ejendomsvaerdiskatHoejPct
            ejendomsvaerdiskat = lavDel + hoejDel
            noter.append("Ejendomsværdiskat er estimeret baseret på ejendomsværdi")
        } else {
            ejendomsvaerdiskat = 0
        }

        // ── 14. AKTIESKAT ──
        let aktieindkomst = data.samletAktieindkomst
        let aktieskat: Double
        if aktieindkomst > 0 {
            let lavDel = min(aktieindkomst, aktieskatGraense) * aktieskatLavPct
            let hoejDel = max(0, aktieindkomst - aktieskatGraense) * aktieskatHoejPct
            aktieskat = lavDel + hoejDel
        } else {
            aktieskat = 0
        }

        // ── 15. SKATTELOFT ──
        // Samlet skatteprocent af personlig indkomst ekskl. kirkeskat og AM-bidrag
        let indkomstSkatter = bundskat + topskat + kommuneskat
        let skatPct = personligIndkomstEfterAM > 0
            ? indkomstSkatter / personligIndkomstEfterAM
            : 0

        var skatteloftReduktion: Double = 0
        if skatPct > skatteloft && personligIndkomstEfterAM > 0 {
            skatteloftReduktion = (skatPct - skatteloft) * personligIndkomstEfterAM
            noter.append("Skatteloft på 52,07% er aktiveret – din skat er reduceret")
        }

        // ── 16. FRADRAGSVÆRDI AF NEGATIV KAPITALINDKOMST ──
        // Håndteres allerede via kommuneskat-grundlaget, men vi noterer det
        if nettoKapital < 0 {
            let negativBeloeb = abs(nettoKapital)
            if negativBeloeb > negativKapitalGraenseEnlig {
                noter.append("Negativ kapitalindkomst over \(DanishNumberFormatter.format(negativKapitalGraenseEnlig)) kr. giver forhøjet fradragsværdi")
            }
        }

        // ── 17. SAMLET BEREGNET SKAT ──
        let samletBeregnetSkat = amBidrag + bundskat + topskat + kommuneskat + kirkeskat +
            ejendomsvaerdiskat + aktieskat - skatteloftReduktion -
            data.rubrik66_indeholdtUdbytteskat // Indeholdt udbytteskat modregnes

        // ── 18. SAMLET BETALT SKAT ──
        let samletBetalt = data.samletBetaltSkat

        // ── 19. RESULTAT ──
        let resultat = samletBetalt - samletBeregnetSkat +
            data.overskydendeSkatTidligereAar - data.restskatTidligereAar

        // ── 20. ESTIMERET TRÆKPROCENT ──
        let samletTrækpct = bruttoIndkomst > 0
            ? (samletBeregnetSkat / bruttoIndkomst) * 100
            : 0

        // ── NOTER ──
        if data.kommuneskattePct == 25.068 && data.kommunenavn.isEmpty {
            noter.append("Kommuneskatteprocent er sat til landsgennemsnittet (25,068%). Angiv din kommune for præcist resultat.")
        }

        if data.rubrik14_personalegoder > 0 {
            noter.append("Personalegoder på \(DanishNumberFormatter.format(data.rubrik14_personalegoder)) kr. er medregnet i indkomsten")
        }

        if topskat > 0 {
            noter.append("Du betaler topskat. Din indkomst overstiger topskattegrænsen på \(DanishNumberFormatter.format(topskatGraense)) kr.")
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
