import Foundation

/// All tax-relevant fields extracted from Skatteoplysninger 2025
struct TaxData: Codable, Equatable {
    // MARK: - Indkomst
    /// Felt 11: Lønindkomst mv. (før AM-bidrag)
    var felt11_loenindkomst: Double = 0

    /// Felt 12: Honorarer mv.
    var felt12_honorarer: Double = 0

    /// Felt 13: Jubilæumsgratiale og fratrædelsesgodtgørelse
    var felt13_jubilaeumsgratiale: Double = 0

    /// Felt 14: Personalegoder
    var felt14_personalegoder: Double = 0

    /// Felt 15: A-indkomst, der ikke er trukket AM-bidrag af
    var felt15_aIndkomstUdenAM: Double = 0

    /// Felt 16: AM-bidrag (arbejdsmarkedsbidrag) – normalt 8% af felt 11
    var felt16_amBidrag: Double = 0

    // MARK: - Kapitalindkomst
    /// Felt 31: Renteindtægter pengeinstitutter
    var felt31_renteindtaegter: Double = 0

    /// Felt 33: Aktieudbytter
    var felt33_aktieudbytter: Double = 0

    /// Felt 41: Renteudgifter pengeinstitutter
    var felt41_renteudgifterBank: Double = 0

    /// Felt 42: Renteudgifter realkredit mv.
    var felt42_renteudgifterRealkredit: Double = 0

    // MARK: - Fradrag
    /// Felt 51: Befordringsfradrag
    var felt51_befordring: Double = 0

    /// Felt 52: Øvrige fradrag i lønindkomst
    var felt52_oevrigeFradrag: Double = 0

    /// Felt 53: Fagforeningskontingent
    var felt53_fagforening: Double = 0

    /// Felt 55: Beskæftigelsesfradrag (beregnes automatisk)
    var felt55_beskaeftigelsesfradrag: Double = 0

    /// Felt 56: Jobfradrag (beregnes automatisk)
    var felt56_jobfradrag: Double = 0

    // MARK: - Betalt skat
    /// Betalt A-skat (indeholdt kildeskat for året)
    var betaltASkat: Double = 0

    /// Betalt B-skat / restskatterater
    var betaltBSkat: Double = 0

    // MARK: - Kommune
    /// Kommuneskatteprocent (default: gennemsnit ca. 25.068%)
    var kommuneskattePct: Double = 25.068

    /// Kirkeskatteprocent (0 hvis man ikke er medlem)
    var kirkeskattePct: Double = 0.0

    // MARK: - Computed
    var totalLoenindkomst: Double {
        felt11_loenindkomst + felt12_honorarer + felt13_jubilaeumsgratiale + felt14_personalegoder + felt15_aIndkomstUdenAM
    }

    var totalRenteudgifter: Double {
        felt41_renteudgifterBank + felt42_renteudgifterRealkredit
    }

    var totalFradrag: Double {
        felt51_befordring + felt52_oevrigeFradrag + felt53_fagforening
    }

    var nettoKapitalindkomst: Double {
        felt31_renteindtaegter + felt33_aktieudbytter - totalRenteudgifter
    }

    var totalBetaltSkat: Double {
        betaltASkat + betaltBSkat
    }
}
