import Foundation
import PDFKit

/// Komplet parser for SKAT Skatteoplysninger PDF 2025
/// Udtrækker ALLE felter og beløb fra den officielle PDF-eksport
final class PDFParser {

    enum ParseError: LocalizedError {
        case couldNotOpenPDF
        case couldNotExtractText
        case noDataFound

        var errorDescription: String? {
            switch self {
            case .couldNotOpenPDF: return "Kunne ikke åbne PDF-filen. Kontrollér at det er en gyldig PDF."
            case .couldNotExtractText: return "Kunne ikke udtrække tekst fra PDF. Filen kan være scannet/billede-baseret."
            case .noDataFound: return "Ingen skatteoplysninger fundet. Er det den rigtige PDF fra skat.dk?"
            }
        }
    }

    /// Et enkelt parset felt med feltcode, label, værdi og rå tekst
    struct ParsedField: Identifiable {
        let id = UUID()
        let feltCode: String       // "11", "40", "askat" etc.
        let label: String          // Beskrivende tekst
        let value: Double          // Parset numerisk værdi
        let rawValue: String       // Rå tekst fra dokumentet
        let confidence: Confidence // Hvor sikker er vi på matchet

        enum Confidence: String, Codable {
            case high = "Høj"      // Direkte feltcode match
            case medium = "Medium" // Label-baseret match
            case low = "Lav"       // Regex-gæt
        }
    }

    /// Resultat af en parsing med statistik
    /// Fix #1: rawText fjernet - indeholdt CPR og sensitiv data
    struct ParseResult {
        let taxData: TaxData
        let fields: [ParsedField]
        let pageCount: Int
        let unknownLines: [String]   // CPR-scrubbet
        let warnings: [String]

        var fieldCount: Int { fields.count }
        var hasData: Bool { !fields.isEmpty }
    }

    // =========================================================================
    // MARK: - PUBLIC API
    // =========================================================================

    /// Parse en Skatteoplysninger PDF og udtræk alt data
    static func parse(url: URL) throws -> ParseResult {
        guard let document = PDFDocument(url: url) else {
            throw ParseError.couldNotOpenPDF
        }

        var fullText = ""
        for i in 0..<document.pageCount {
            guard let page = document.page(at: i) else { continue }
            if let text = page.string {
                fullText += text + "\n--- SIDE \(i+1) ---\n"
            }
        }

        guard !fullText.isEmpty else {
            throw ParseError.couldNotExtractText
        }

        return try extractAllData(from: fullText, pageCount: document.pageCount)
    }

    /// Parse fra ren tekst (clipboard, DOM-scraping)
    static func parseText(_ text: String) throws -> ParseResult {
        return try extractAllData(from: text, pageCount: 1)
    }

    /// Bekvemmeligheds-wrapper der returnerer tuple som før
    static func parseLegacy(url: URL) throws -> (TaxData, [ParsedField]) {
        let result = try parse(url: url)
        return (result.taxData, result.fields)
    }

    // =========================================================================
    // MARK: - KOMPLET FELT-MAPPING
    // =========================================================================

    /// Alle kendte rubrikker og deres varianter i Skatteoplysninger
    private static let rubrikMapping: [(rubrik: String, patterns: [String], description: String)] = [
        // INDKOMST
        ("11", ["lønindkomst", "løn mv", "a-indkomst am-bidragspligtig", "indkomst.*am-pligtig"], "Lønindkomst mv."),
        ("12", ["honorar", "b-indkomst.*am-bidragspligtig", "vederlag"], "Honorarer (B-indkomst)"),
        ("13", ["jubilæum", "fratrædelsesgodtgørelse", "gratiale"], "Jubilæumsgratiale/fratrædelsesgodtgørelse"),
        ("14", ["personalegod", "fri bil", "fri telefon", "multimediebeskatning", "sundhedsforsikring", "fri bolig"], "Personalegoder"),
        ("15", ["a-indkomst.*ikke.*am", "a-indkomst uden am"], "A-indkomst uden AM-bidrag"),
        ("16", ["am-bidrag", "arbejdsmarkedsbidrag"], "AM-bidrag"),
        ("17", ["udenlandsk indkomst", "indkomst.*udland"], "Udenlandsk indkomst"),
        ("18", ["udbytte.*dansk.*selskab"], "Udbytte danske selskaber"),
        ("19", ["virksomhed.*overskud", "selvstændig", "overskud.*virksomhed"], "Virksomhedsoverskud"),

        // PENSION & OVERFØRSLER
        ("20", ["folkepension", "førtidspension"], "Folkepension/førtidspension"),
        ("21", ["atp", "andre pensioner"], "ATP/andre pensioner"),
        ("22", ["privat.*pension", "livrente.*udbetaling", "ratepension.*udbetaling"], "Privat pensionsudbetaling"),
        ("23", ["tjenestemandspension"], "Tjenestemandspension"),
        ("24", ["efterløn"], "Efterløn"),
        ("25", ["dagpenge", "sygedagpenge", "barselsdagpenge"], "Dagpenge"),
        ("26", ["kontanthjælp", "integrationsydelse"], "Kontanthjælp mv."),
        ("27", ["statens uddannelsesstøtte", "\\bsu\\b"], "SU"),
        ("28", ["andre.*a-indkomst", "øvrig.*a-indkomst"], "Andre A-indkomster"),
        ("29", ["udenlandsk.*pension", "pension.*udland"], "Udenlandsk pension"),

        // KAPITALINDKOMST
        ("30", ["renteindtægt.*pengeinstitut", "renteindtægt.*bank", "renter.*indestående"], "Renteindtægt pengeinstitut"),
        ("31", ["renteindtægt.*obligation", "renteindtægt.*pantebrev"], "Renteindtægt obligationer"),
        ("32", ["renteindtægt.*udlån", "renteindtægt.*tilgodehavende"], "Renteindtægt udlån"),
        ("33", ["aktieudbytte.*dansk", "udbytte.*aktier.*dansk"], "Aktieudbytte danske"),
        ("34", ["aktieudbytte.*udenlandsk", "udbytte.*aktier.*udenland"], "Aktieudbytte udenlandske"),
        ("35", ["gevinst.*aktie", "tab.*aktie", "aktie.*gevinst"], "Gevinst/tab aktier"),
        ("36", ["anden.*kapitalindkomst", "øvrig.*kapitalindkomst"], "Anden kapitalindkomst"),
        ("37", ["lejeværdi", "ejendomsværdiskat.*grundlag"], "Lejeværdi/ejendomsværdi"),
        ("38", ["udlejningsejendom", "overskud.*udlejning", "underskud.*udlejning"], "Udlejningsejendom"),
        ("39", ["kursregulering", "kursgevinst", "kurstab"], "Kursregulering"),

        // RENTEUDGIFTER
        ("40", ["renteudgift.*pengeinstitut", "renteudgift.*bank", "renter.*gæld.*bank", "renteudgifter.*realkreditinstitut"], "Renteudgifter pengeinstitut/realkredit"),
        ("41", ["renteudgift.*realkredit", "renter.*realkreditlån"], "Renteudgifter realkredit"),
        ("42", ["renteudgift.*studielån", "renteudgift.*su-lån", "renter.*su"], "Renteudgifter studielån"),
        ("43", ["renteudgift.*pantebrev", "renteudgift.*andre.*lån"], "Renteudgifter andre lån"),
        ("44", ["renteudgift.*offentlig", "renter.*det offentlige"], "Renteudgifter offentlig gæld"),
        ("45", ["kapitalpension.*indskud", "bidrag.*kapitalpension"], "Kapitalpension indskud"),
        ("46", ["ratepension.*indskud", "indskud.*ratepension", "bidrag.*ratepension"], "Ratepension indskud"),
        ("47", ["livrente.*indskud", "indskud.*livrente", "privat.*livrente"], "Livrente indskud"),
        ("48", ["arbejdsmarkedspension.*bidrag", "obligatorisk.*pension", "pensionsbidrag"], "Arbejdsmarkedspension"),
        ("49", ["andre.*kapitalfradrag", "øvrige.*kapitalfradrag"], "Andre kapitalfradrag"),

        // LIGNINGSMÆSSIGE FRADRAG
        ("50", ["befordring", "kørselsfradrag", "transport.*bolig.*arbejd"], "Befordringsfradrag"),
        ("51", ["a-kasse", "arbejdsløshedskasse"], "A-kasse kontingent"),
        ("52", ["fagforening", "fagligt kontingent"], "Fagforeningskontingent"),
        ("53", ["efterlønsbidrag", "bidrag.*efterløn"], "Efterlønsbidrag"),
        ("54", ["gave.*fradrag", "gaver.*godkendt", "velgørenhed"], "Gavefradrag"),
        ("55", ["underholdsbidrag"], "Underholdsbidrag"),
        ("56", ["øvrige.*lønmodtagerudgift", "andre.*lønudgift"], "Øvrige lønmodtagerudgifter"),
        ("57", ["beskæftigelsesfradrag"], "Beskæftigelsesfradrag"),
        ("58", ["jobfradrag"], "Jobfradrag"),
        ("59", ["andre.*fradrag", "øvrige.*ligningsmæssige.*fradrag", "extra.*pensionsfradrag"], "Andre fradrag"),

        // EJENDOM
        ("60", ["ejendomsværdiskat"], "Ejendomsværdiskat"),
        ("61", ["ejendomsværdi.*vurdering", "offentlig.*vurdering"], "Ejendomsværdi"),
        ("62", ["grundskyld"], "Grundskyld"),
        ("63", ["indkomst.*ejendom", "lejeindtægt"], "Indkomst fra ejendom"),

        // SKAT
        ("66", ["indeholdt.*udbytteskat", "udbytteskat.*indeholdt"], "Indeholdt udbytteskat"),
        ("67", ["skat.*udlandet", "betalt.*skat.*udland", "creditlempelse"], "Skat betalt i udlandet"),
        ("68", ["acontoskat"], "Acontoskat"),
        ("69", ["andre.*skattebeløb"], "Andre skattebeløb"),
    ]

    /// Specielle labels der ikke er rubriknummererede
    private static let specialMapping: [(code: String, patterns: [String], description: String)] = [
        ("askat", ["indeholdt.*a-skat", "a-skat.*indeholdt", "a-skat i alt", "samlet.*a-skat", "kildeskat"], "Indeholdt A-skat"),
        ("bskat", ["b-skat", "foreløbig.*skat.*betalt"], "Betalt B-skat"),
        ("ambetalt", ["am-bidrag.*betalt", "betalt.*am-bidrag", "indbetalt.*am"], "AM-bidrag betalt"),
        ("udbytteskatbetalt", ["udbytteskat.*betalt", "betalt.*udbytteskat"], "Udbytteskat betalt"),
        ("ejdskatbetalt", ["ejendomsværdiskat.*betalt", "betalt.*ejendomsværdiskat"], "Ejendomsværdiskat betalt"),
        ("restskat", ["restskat.*tidligere", "restskat.*20"], "Restskat tidligere år"),
        ("overskydende", ["overskydende.*skat", "tilbagebetaling"], "Overskydende skat tidligere"),
    ]

    /// Kommune-matching
    private static let kommunePattern = #"(?:kommune|bopælskommune)[:\s]+([A-ZÆØÅa-zæøå\s]+?)(?:\s+\d|\s*$)"#

    // =========================================================================
    // MARK: - EXTRACTION ENGINE
    // =========================================================================

    private static func extractAllData(from text: String, pageCount: Int) throws -> ParseResult {
        var data = TaxData()
        var fields: [ParsedField] = []
        var unknownLines: [String] = []
        var warnings: [String] = []
        var matchedCodes = Set<String>()

        let lines = text.components(separatedBy: .newlines)

        // ── PASS 1: Direkte rubrik-nummer matching ──
        for i in 0..<lines.count {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty else { continue }

            // Match "Rubrik XX", "Felt XX", "XX -", "XX:"
            if let (code, value, rawValue) = matchRubrikNumber(line: line, nextLine: i+1 < lines.count ? lines[i+1] : nil) {
                let desc = rubrikDescription(for: code)
                let field = ParsedField(feltCode: code, label: desc, value: value, rawValue: rawValue, confidence: .high)
                if !matchedCodes.contains(code) {
                    fields.append(field)
                    matchedCodes.insert(code)
                    applyField(field, to: &data)
                    data.parsetFelter[code] = value
                }
            }
        }

        // ── PASS 2: Label-baseret matching ──
        for i in 0..<lines.count {
            let line = lines[i].trimmingCharacters(in: .whitespaces)
            guard !line.isEmpty else { continue }
            let lowered = line.lowercased()

            // Rubrik-mapping
            for mapping in rubrikMapping {
                guard !matchedCodes.contains(mapping.rubrik) else { continue }
                for pattern in mapping.patterns {
                    if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                        let range = NSRange(lowered.startIndex..., in: lowered)
                        if regex.firstMatch(in: lowered, range: range) != nil {
                            if let value = extractBestAmount(from: line, nextLine: i+1 < lines.count ? lines[i+1] : nil) {
                                let field = ParsedField(feltCode: mapping.rubrik, label: mapping.description, value: value.amount, rawValue: value.raw, confidence: .medium)
                                fields.append(field)
                                matchedCodes.insert(mapping.rubrik)
                                applyField(field, to: &data)
                                data.parsetFelter[mapping.rubrik] = value.amount
                            }
                            break
                        }
                    }
                }
            }

            // Special mapping (A-skat, B-skat osv.)
            for mapping in specialMapping {
                guard !matchedCodes.contains(mapping.code) else { continue }
                for pattern in mapping.patterns {
                    if let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) {
                        let range = NSRange(lowered.startIndex..., in: lowered)
                        if regex.firstMatch(in: lowered, range: range) != nil {
                            if let value = extractBestAmount(from: line, nextLine: i+1 < lines.count ? lines[i+1] : nil) {
                                let field = ParsedField(feltCode: mapping.code, label: mapping.description, value: value.amount, rawValue: value.raw, confidence: .medium)
                                fields.append(field)
                                matchedCodes.insert(mapping.code)
                                applyField(field, to: &data)
                                data.parsetFelter[mapping.code] = value.amount
                            }
                            break
                        }
                    }
                }
            }
        }

        // ── PASS 3: Kommune-info ──
        if let regex = try? NSRegularExpression(pattern: kommunePattern, options: .caseInsensitive) {
            let range = NSRange(text.startIndex..., in: text)
            if let match = regex.firstMatch(in: text, range: range),
               let nameRange = Range(match.range(at: 1), in: text) {
                data.kommunenavn = String(text[nameRange]).trimmingCharacters(in: .whitespaces)
            }
        }

        // ── PASS 4: Find ukendte linjer med beløb (til brugerverifikation) ──
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard !trimmed.isEmpty, trimmed.count > 5 else { continue }

            // Har linjen et beløb?
            if let _ = extractBestAmount(from: trimmed, nextLine: nil) {
                // Er den allerede matchet?
                let alreadyMatched = fields.contains { field in
                    trimmed.contains(field.rawValue) || trimmed.contains(field.label)
                }
                if !alreadyMatched && !trimmed.hasPrefix("---") {
                    // Fix #2: Scrub CPR numbers before displaying
                    let cprPattern = #"\d{6}-?\d{4}"#
                    if let cprRegex = try? NSRegularExpression(pattern: cprPattern) {
                        let scrubRange = NSRange(trimmed.startIndex..., in: trimmed)
                        let sanitized = cprRegex.stringByReplacingMatches(in: trimmed, range: scrubRange, withTemplate: "XXXXXX-XXXX")
                        unknownLines.append(sanitized)
                    } else {
                        unknownLines.append(trimmed)
                    }
                }
            }
        }
        data.ukendte_linjer = unknownLines

        // ── PASS 5: Beregn auto-felter hvis de mangler ──
        if data.rubrik16_amBidrag == 0 && data.samletLoenindkomst > 0 {
            data.rubrik16_amBidrag = data.beregnetAMBidrag
            warnings.append("AM-bidrag er estimeret til 8% af lønindkomst, da det ikke blev fundet i dokumentet.")
        }

        // Antal arbejdsgivere
        let arbPattern = #"(?:arbejdsgiver|indberettet af|CVR)"#
        if let arbRegex = try? NSRegularExpression(pattern: arbPattern, options: .caseInsensitive) {
            let range = NSRange(text.startIndex..., in: text)
            data.antalArbejdsgivere = arbRegex.numberOfMatches(in: text, range: range)
        }

        // CPR check
        let cprPattern = #"\d{6}-?\d{4}"#
        if let cprRegex = try? NSRegularExpression(pattern: cprPattern) {
            let range = NSRange(text.startIndex..., in: text)
            data.harCPR = cprRegex.firstMatch(in: text, range: range) != nil
        }

        // Validering
        if fields.isEmpty {
            throw ParseError.noDataFound
        }

        if data.betaltASkat == 0 && data.samletLoenindkomst > 0 {
            warnings.append("Betalt A-skat blev ikke fundet i dokumentet. Resultatberegningen vil være ufuldstændig.")
        }

        return ParseResult(
            taxData: data,
            fields: fields.sorted { $0.feltCode.localizedStandardCompare($1.feltCode) == .orderedAscending },
            pageCount: pageCount,
            unknownLines: Array(unknownLines.prefix(20)),
            warnings: warnings
        )
    }

    // =========================================================================
    // MARK: - MATCHING HELPERS
    // =========================================================================

    /// Match direkte rubrikkode i teksten: "Rubrik 11", "Felt 41", "11 -", "11:"
    private static func matchRubrikNumber(line: String, nextLine: String?) -> (code: String, value: Double, raw: String)? {
        let patterns = [
            // "Felt 11: 450.000,00" eller "Rubrik 11  450.000"
            #"(?:Felt|Rubrik|felt|rubrik)\s*(\d{1,3})\s*[:\-\s]+.*?([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)"#,
            // "11 - Lønindkomst  450.000,00"
            #"^(\d{1,3})\s*[\-:]\s+[A-ZÆØÅa-zæøå].+?([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)\s*$"#,
            // "11    450.000,00"
            #"^(\d{1,3})\s{2,}([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)\s*$"#,
        ]

        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(line.startIndex..., in: line)
            if let match = regex.firstMatch(in: line, range: range),
               let codeRange = Range(match.range(at: 1), in: line),
               let valueRange = Range(match.range(at: 2), in: line) {
                let code = String(line[codeRange])
                let rawValue = String(line[valueRange])
                guard let codeInt = Int(code), codeInt >= 11, codeInt <= 69 else { continue }
                if let value = DanishNumberFormatter.parse(rawValue) {
                    return (code, value, rawValue)
                }
            }
        }

        // Tjek om rubrik-nummer er på denne linje og beløbet er på næste
        if let next = nextLine {
            let codePattern = #"(?:Felt|Rubrik|felt|rubrik)\s*(\d{1,3})"#
            if let regex = try? NSRegularExpression(pattern: codePattern),
               let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
               let codeRange = Range(match.range(at: 1), in: line) {
                let code = String(line[codeRange])
                guard let codeInt = Int(code), codeInt >= 11, codeInt <= 69 else { return nil }
                let trimmedNext = next.trimmingCharacters(in: .whitespaces)
                if let value = DanishNumberFormatter.parse(trimmedNext) {
                    return (code, value, trimmedNext)
                }
            }
        }

        return nil
    }

    /// Udtraek det bedste beloeb fra en linje
    /// Foretraekker det SIDSTE tal (beloeb staar typisk til hoejre i tabeller)
    /// Haandterer ogsaa negative tal (trailing minus: "1.234,56-")
    private static func extractBestAmount(from line: String, nextLine: String?) -> (amount: Double, raw: String)? {
        // Find alle beloeb i linjen (inkl. muligt trailing minus)
        let pattern = #"-?([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)(?:-|\s|$)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(line.startIndex..., in: line)
        let matches = regex.matches(in: line, range: range)

        var lastAmount: Double? = nil
        var lastRaw: String = ""

        for match in matches {
            guard let fullRange = Range(match.range, in: line) else { continue }
            let fullMatch = String(line[fullRange]).trimmingCharacters(in: .whitespaces)

            if let valueRange = Range(match.range(at: 1), in: line) {
                let rawValue = String(line[valueRange])
                if let value = DanishNumberFormatter.parse(rawValue), value > 1 {
                    // Check for trailing minus (Danish format for negative)
                    let isNegative = fullMatch.hasSuffix("-") || fullMatch.hasPrefix("-")
                    let finalValue = isNegative ? -value : value

                    // Brug det SIDSTE tal paa linjen (ikke stoerste), da beloeb staar til hoejre
                    lastAmount = finalValue
                    lastRaw = rawValue
                }
            }
        }

        if let amount = lastAmount {
            return (amount, lastRaw)
        }

        // Proev naeste linje
        if let next = nextLine {
            let trimmedNext = next.trimmingCharacters(in: .whitespaces)
            if let value = DanishNumberFormatter.parse(trimmedNext), value > 1 {
                return (value, trimmedNext)
            }
        }

        return nil
    }

    /// Rubrik-beskrivelse fra kode
    private static func rubrikDescription(for code: String) -> String {
        rubrikMapping.first { $0.rubrik == code }?.description ?? "Rubrik \(code)"
    }

    // =========================================================================
    // MARK: - APPLY FIELD TO TAXDATA
    // =========================================================================

    private static func applyField(_ field: ParsedField, to data: inout TaxData) {
        switch field.feltCode {
        // Indkomst
        case "11": data.rubrik11_loenindkomst = field.value
        case "12": data.rubrik12_honorarer = field.value
        case "13": data.rubrik13_jubilaeumsgratiale = field.value
        case "14": data.rubrik14_personalegoder = field.value
        case "15": data.rubrik15_aIndkomstUdenAM = field.value
        case "16": data.rubrik16_amBidrag = field.value
        case "17": data.rubrik17_udenlandskIndkomst = field.value
        case "18": data.rubrik18_udbytteDansk = field.value
        case "19": data.rubrik19_virksomhedsoverskud = field.value

        // Pension & overførsler
        case "20": data.rubrik20_folkepension = field.value
        case "21": data.rubrik21_atp = field.value
        case "22": data.rubrik22_privatPension = field.value
        case "23": data.rubrik23_tjenestemandspension = field.value
        case "24": data.rubrik24_efterloen = field.value
        case "25": data.rubrik25_dagpenge = field.value
        case "26": data.rubrik26_kontanthjaelp = field.value
        case "27": data.rubrik27_su = field.value
        case "28": data.rubrik28_andreAIndkomster = field.value
        case "29": data.rubrik29_udenlandskPension = field.value

        // Kapitalindkomst
        case "30": data.rubrik30_renteindtaegterBank = field.value
        case "31": data.rubrik31_renteindtaegterObligationer = field.value
        case "32": data.rubrik32_renteindtaegterUdlaan = field.value
        case "33": data.rubrik33_aktieudbytteDansk = field.value
        case "34": data.rubrik34_aktieudbytteUdenlandsk = field.value
        case "35": data.rubrik35_aktiegevinstTab = field.value
        case "36": data.rubrik36_andenKapitalindkomst = field.value
        case "37": data.rubrik37_lejevaerdi = field.value
        case "38": data.rubrik38_udlejningsejendom = field.value
        case "39": data.rubrik39_kursregulering = field.value

        // Renteudgifter
        case "40": data.rubrik40_renteudgifterBank = field.value
        case "41": data.rubrik41_renteudgifterRealkredit = field.value
        case "42": data.rubrik42_renteudgifterStudielaan = field.value
        case "43": data.rubrik43_renteudgifterAndreLaan = field.value
        case "44": data.rubrik44_renteudgifterOffentlig = field.value
        case "45": data.rubrik45_kapitalpensionIndskud = field.value
        case "46": data.rubrik46_ratepensionIndskud = field.value
        case "47": data.rubrik47_livrenteIndskud = field.value
        case "48": data.rubrik48_arbejdsmarkedspension = field.value
        case "49": data.rubrik49_andreKapitalfradrag = field.value

        // Ligningsmæssige fradrag
        case "50": data.rubrik50_befordring = field.value
        case "51": data.rubrik51_akasse = field.value
        case "52": data.rubrik52_fagforening = field.value
        case "53": data.rubrik53_efterloensbidrag = field.value
        case "54": data.rubrik54_gaver = field.value
        case "55": data.rubrik55_underholdsbidrag = field.value
        case "56": data.rubrik56_oevrigeUdgifter = field.value
        case "57": data.rubrik57_beskaeftigelsesfradrag = field.value
        case "58": data.rubrik58_jobfradrag = field.value
        case "59": data.rubrik59_andreFradrag = field.value

        // Ejendom
        case "60": data.rubrik60_ejendomsvaerdiskat = field.value
        case "61": data.rubrik61_ejendomsvaerdi = field.value
        case "62": data.rubrik62_grundskyld = field.value
        case "63": data.rubrik63_indkomstEjendom = field.value

        // Skat
        case "66": data.rubrik66_indeholdtUdbytteskat = field.value
        case "67": data.rubrik67_betaltSkatUdlandet = field.value
        case "68": data.rubrik68_acontoskat = field.value
        case "69": data.rubrik69_andreSkattebeloeb = field.value

        // Special codes
        case "askat": data.betaltASkat = field.value
        case "bskat": data.betaltBSkat = field.value
        case "ambetalt": data.betaltAMBidrag = field.value
        case "udbytteskatbetalt": data.betaltUdbytteskat = field.value
        case "ejdskatbetalt": data.betaltEjendomsvaerdiskat = field.value
        case "restskat": data.restskatTidligereAar = field.value
        case "overskydende": data.overskydendeSkatTidligereAar = field.value

        default: break
        }
    }
}
