import Foundation

/// Komplet datamodel for ALLE felter fra Skatteoplysninger 2025
/// Dækker rubrik 11-69 + betalt skat + kommuneoplysninger
struct TaxData: Codable, Equatable {

    // =========================================================================
    // MARK: - RUBRIK 11-19: PERSONLIG INDKOMST / LØNINDKOMST
    // =========================================================================

    /// Rubrik 11: Lønindkomst, honorarer mv. (A-indkomst, AM-bidragspligtig)
    var rubrik11_loenindkomst: Double = 0

    /// Rubrik 12: Honorarer, vederlag mv. (B-indkomst, AM-bidragspligtig)
    var rubrik12_honorarer: Double = 0

    /// Rubrik 13: Jubilæumsgratiale og fratrædelsesgodtgørelse
    var rubrik13_jubilaeumsgratiale: Double = 0

    /// Rubrik 14: Personalegoder (fri bil, fri telefon, sundhedsforsikring mv.)
    var rubrik14_personalegoder: Double = 0

    /// Rubrik 15: A-indkomst, der ikke er trukket AM-bidrag af
    var rubrik15_aIndkomstUdenAM: Double = 0

    /// Rubrik 16: AM-bidrag beregnet af rubrik 11+12+13+14
    var rubrik16_amBidrag: Double = 0

    /// Rubrik 17: Udenlandsk indkomst
    var rubrik17_udenlandskIndkomst: Double = 0

    /// Rubrik 18: Udbytte fra danske selskaber (beskattet med udbytteskat)
    var rubrik18_udbytteDansk: Double = 0

    /// Rubrik 19: Overskud af virksomhed / selvstændig
    var rubrik19_virksomhedsoverskud: Double = 0

    // =========================================================================
    // MARK: - RUBRIK 20-29: PENSION & OVERFØRSLER
    // =========================================================================

    /// Rubrik 20: Folkepension, førtidspension
    var rubrik20_folkepension: Double = 0

    /// Rubrik 21: ATP og andre pensioner
    var rubrik21_atp: Double = 0

    /// Rubrik 22: Privat pensionsudbetalinger (livrente, ratepension)
    var rubrik22_privatPension: Double = 0

    /// Rubrik 23: Tjenestemandspension
    var rubrik23_tjenestemandspension: Double = 0

    /// Rubrik 24: Efterløn
    var rubrik24_efterloen: Double = 0

    /// Rubrik 25: Dagpenge, sygedagpenge, barselsdagpenge
    var rubrik25_dagpenge: Double = 0

    /// Rubrik 26: Kontanthjælp og andre overførsler
    var rubrik26_kontanthjaelp: Double = 0

    /// Rubrik 27: SU (Statens Uddannelsesstøtte)
    var rubrik27_su: Double = 0

    /// Rubrik 28: Andre A-indkomster (ikke kategoriseret)
    var rubrik28_andreAIndkomster: Double = 0

    /// Rubrik 29: Indkomst fra udlandet – pension
    var rubrik29_udenlandskPension: Double = 0

    // =========================================================================
    // MARK: - RUBRIK 30-39: KAPITALINDKOMST
    // =========================================================================

    /// Rubrik 30: Renteindtægt af indestående i pengeinstitutter (bank)
    var rubrik30_renteindtaegterBank: Double = 0

    /// Rubrik 31: Renteindtægt af obligationer, pantebreve mv.
    var rubrik31_renteindtaegterObligationer: Double = 0

    /// Rubrik 32: Renteindtægt af udlån, tilgodehavender
    var rubrik32_renteindtaegterUdlaan: Double = 0

    /// Rubrik 33: Udbytte af aktier – danske
    var rubrik33_aktieudbytteDansk: Double = 0

    /// Rubrik 34: Udbytte af aktier – udenlandske
    var rubrik34_aktieudbytteUdenlandsk: Double = 0

    /// Rubrik 35: Gevinst/tab aktier (aktieindkomst)
    var rubrik35_aktiegevinstTab: Double = 0

    /// Rubrik 36: Anden kapitalindkomst
    var rubrik36_andenKapitalindkomst: Double = 0

    /// Rubrik 37: Lejeværdi af egen bolig / ejendomsværdiskat-grundlag
    var rubrik37_lejevaerdi: Double = 0

    /// Rubrik 38: Overskud/underskud af udlejningsejendom
    var rubrik38_udlejningsejendom: Double = 0

    /// Rubrik 39: Gevinst/tab kursregulering
    var rubrik39_kursregulering: Double = 0

    // =========================================================================
    // MARK: - RUBRIK 40-49: RENTEUDGIFTER & KAPITALUDGIFTER
    // =========================================================================

    /// Rubrik 40: Renteudgifter af gæld til pengeinstitutter
    var rubrik40_renteudgifterBank: Double = 0

    /// Rubrik 41: Renteudgifter af realkreditlån
    var rubrik41_renteudgifterRealkredit: Double = 0

    /// Rubrik 42: Renteudgifter af studielån (SU-lån)
    var rubrik42_renteudgifterStudielaan: Double = 0

    /// Rubrik 43: Renteudgifter af pantebreve, andre lån
    var rubrik43_renteudgifterAndreLaan: Double = 0

    /// Rubrik 44: Renteudgifter af gæld til det offentlige
    var rubrik44_renteudgifterOffentlig: Double = 0

    /// Rubrik 45: Bidrag til kapitalpension (indskud)
    var rubrik45_kapitalpensionIndskud: Double = 0

    /// Rubrik 46: Indskud på ratepension
    var rubrik46_ratepensionIndskud: Double = 0

    /// Rubrik 47: Indskud på privat livrente
    var rubrik47_livrenteIndskud: Double = 0

    /// Rubrik 48: Bidrag til arbejdsmarkedspension (obligatorisk)
    var rubrik48_arbejdsmarkedspension: Double = 0

    /// Rubrik 49: Andre kapitalfradrag
    var rubrik49_andreKapitalfradrag: Double = 0

    // =========================================================================
    // MARK: - RUBRIK 50-59: LIGNINGSMÆSSIGE FRADRAG
    // =========================================================================

    /// Rubrik 50: Befordringsfradrag (kørsel bolig-arbejde)
    var rubrik50_befordring: Double = 0

    /// Rubrik 51: A-kassekontingent
    var rubrik51_akasse: Double = 0

    /// Rubrik 52: Fagforeningskontingent
    var rubrik52_fagforening: Double = 0

    /// Rubrik 53: Bidrag til efterlønsordning
    var rubrik53_efterloensbidrag: Double = 0

    /// Rubrik 54: Gaver til godkendte foreninger (gavefradrag)
    var rubrik54_gaver: Double = 0

    /// Rubrik 55: Underholdsbidrag
    var rubrik55_underholdsbidrag: Double = 0

    /// Rubrik 56: Øvrige lønmodtagerudgifter (over bundgrænse)
    var rubrik56_oevrigeUdgifter: Double = 0

    /// Rubrik 57: Beskæftigelsesfradrag (beregnes automatisk)
    var rubrik57_beskaeftigelsesfradrag: Double = 0

    /// Rubrik 58: Jobfradrag (beregnes automatisk)
    var rubrik58_jobfradrag: Double = 0

    /// Rubrik 59: Ekstra pensionsfradrag / andre ligningsmæssige fradrag
    var rubrik59_andreFradrag: Double = 0

    // =========================================================================
    // MARK: - RUBRIK 60-69: EJENDOM & ANDET
    // =========================================================================

    /// Rubrik 60: Ejendomsværdiskat (beregnet)
    var rubrik60_ejendomsvaerdiskat: Double = 0

    /// Rubrik 61: Ejendomsværdi (offentlig vurdering)
    var rubrik61_ejendomsvaerdi: Double = 0

    /// Rubrik 62: Grundskyld betalt
    var rubrik62_grundskyld: Double = 0

    /// Rubrik 63: Indkomst fra ejendom (udlejning mv.)
    var rubrik63_indkomstEjendom: Double = 0

    /// Rubrik 66: Indeholdt udbytteskat (27%)
    var rubrik66_indeholdtUdbytteskat: Double = 0

    /// Rubrik 67: Betalt skat i udlandet (credit / exemption)
    var rubrik67_betaltSkatUdlandet: Double = 0

    /// Rubrik 68: Acontoskat virksomheder
    var rubrik68_acontoskat: Double = 0

    /// Rubrik 69: Andre skattebeløb
    var rubrik69_andreSkattebeloeb: Double = 0

    // =========================================================================
    // MARK: - BETALT SKAT (ikke rubriknummererede)
    // =========================================================================

    /// Indeholdt A-skat i alt for hele året
    var betaltASkat: Double = 0

    /// Betalt B-skat / foreløbig skat
    var betaltBSkat: Double = 0

    /// AM-bidrag allerede betalt (normalt = rubrik16)
    var betaltAMBidrag: Double = 0

    /// Indeholdt udbytteskat
    var betaltUdbytteskat: Double = 0

    /// Ejendomsværdiskat betalt via forskudsopgørelsen
    var betaltEjendomsvaerdiskat: Double = 0

    /// Restskat fra tidligere år
    var restskatTidligereAar: Double = 0

    /// Overskydende skat fra tidligere år
    var overskydendeSkatTidligereAar: Double = 0

    // =========================================================================
    // MARK: - KOMMUNE & KIRKE
    // =========================================================================

    /// Kommuneskatteprocent (default: landsgennemsnit 25.068%)
    var kommuneskattePct: Double = 25.068

    /// Kirkeskatteprocent (0 hvis ikke medlem af folkekirken)
    var kirkeskattePct: Double = 0.0

    /// Kommunenavn (parset fra dokument)
    var kommunenavn: String = ""

    // =========================================================================
    // MARK: - METADATA (parset fra dokumentet)
    // =========================================================================

    /// CPR-nummer (vises IKKE – kun til intern validering)
    var harCPR: Bool = false

    /// Skatteår
    var skatteaar: Int = 2025

    /// Antal arbejdsgivere indberettet
    var antalArbejdsgivere: Int = 0

    /// Rå-felter der blev parset (til debug/verifikation)
    var parsetFelter: [String: Double] = [:]

    /// Ikke-genkendte linjer med beløb (til brugerverifikation)
    var ukendte_linjer: [String] = []

    // =========================================================================
    // MARK: - COMPUTED PROPERTIES
    // =========================================================================

    /// Samlet lønindkomst (AM-bidragspligtig)
    var samletLoenindkomst: Double {
        rubrik11_loenindkomst + rubrik12_honorarer +
        rubrik13_jubilaeumsgratiale + rubrik14_personalegoder
    }

    /// Samlet personlig indkomst FØR AM-bidrag
    var samletPersonligIndkomstFoerAM: Double {
        samletLoenindkomst + rubrik15_aIndkomstUdenAM +
        rubrik19_virksomhedsoverskud + rubrik20_folkepension +
        rubrik21_atp + rubrik22_privatPension +
        rubrik23_tjenestemandspension + rubrik24_efterloen +
        rubrik25_dagpenge + rubrik26_kontanthjaelp +
        rubrik27_su + rubrik28_andreAIndkomster +
        rubrik29_udenlandskPension + rubrik17_udenlandskIndkomst
    }

    /// AM-bidrag (8% af AM-pligtig indkomst)
    var beregnetAMBidrag: Double {
        (rubrik11_loenindkomst + rubrik12_honorarer +
         rubrik13_jubilaeumsgratiale + rubrik14_personalegoder +
         rubrik19_virksomhedsoverskud) * 0.08
    }

    /// Samlet personlig indkomst EFTER AM-bidrag
    var samletPersonligIndkomstEfterAM: Double {
        samletPersonligIndkomstFoerAM - (rubrik16_amBidrag > 0 ? rubrik16_amBidrag : beregnetAMBidrag) -
        rubrik46_ratepensionIndskud - rubrik47_livrenteIndskud - rubrik48_arbejdsmarkedspension
    }

    /// Samlet positiv kapitalindkomst
    var samletKapitalindtaegter: Double {
        rubrik30_renteindtaegterBank + rubrik31_renteindtaegterObligationer +
        rubrik32_renteindtaegterUdlaan + rubrik36_andenKapitalindkomst +
        rubrik38_udlejningsejendom + rubrik63_indkomstEjendom
    }

    /// Samlet renteudgifter
    var samletRenteudgifter: Double {
        rubrik40_renteudgifterBank + rubrik41_renteudgifterRealkredit +
        rubrik42_renteudgifterStudielaan + rubrik43_renteudgifterAndreLaan +
        rubrik44_renteudgifterOffentlig + rubrik49_andreKapitalfradrag
    }

    /// Netto kapitalindkomst (kan være negativ)
    var nettoKapitalindkomst: Double {
        samletKapitalindtaegter - samletRenteudgifter
    }

    /// Aktieindkomst (beskattes separat)
    var samletAktieindkomst: Double {
        rubrik33_aktieudbytteDansk + rubrik34_aktieudbytteUdenlandsk +
        rubrik35_aktiegevinstTab
    }

    /// Samlet ligningsmæssige fradrag
    var samletLigningsmaessigeFradrag: Double {
        rubrik50_befordring + rubrik51_akasse + rubrik52_fagforening +
        rubrik53_efterloensbidrag + rubrik54_gaver + rubrik55_underholdsbidrag +
        rubrik56_oevrigeUdgifter + rubrik57_beskaeftigelsesfradrag +
        rubrik58_jobfradrag + rubrik59_andreFradrag
    }

    /// Skattepligtig indkomst (den centrale beregning)
    var skattepligtigIndkomst: Double {
        samletPersonligIndkomstEfterAM + nettoKapitalindkomst - samletLigningsmaessigeFradrag
    }

    /// Samlet betalt skat i alt
    /// NB: betaltUdbytteskat og rubrik66 kan vaere samme beloeb - brug max for at undgaa dobbelt-taelling
    var samletBetaltSkat: Double {
        betaltASkat + betaltBSkat + betaltAMBidrag +
        max(betaltUdbytteskat, rubrik66_indeholdtUdbytteskat) +
        betaltEjendomsvaerdiskat +
        rubrik67_betaltSkatUdlandet + rubrik68_acontoskat
    }
}
