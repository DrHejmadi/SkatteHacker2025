import Foundation
import PDFKit

/// Parser for SKAT Skatteoplysninger PDF 2025
/// Udtrækker nøgletal fra den officielle PDF-eksport
final class PDFParser {

    enum ParseError: LocalizedError {
        case couldNotOpenPDF
        case couldNotExtractText
        case noDataFound

        var errorDescription: String? {
            switch self {
            case .couldNotOpenPDF: return "Kunne ikke åbne PDF-filen"
            case .couldNotExtractText: return "Kunne ikke udtrække tekst fra PDF"
            case .noDataFound: return "Ingen skatteoplysninger fundet i PDF"
            }
        }
    }

    /// Parsed felt med feltcode, label og værdi
    struct ParsedField {
        let feltCode: String
        let label: String
        let value: Double
        let rawValue: String
    }

    /// Parse en Skatteoplysninger PDF og udtræk TaxData
    static func parse(url: URL) throws -> (TaxData, [ParsedField]) {
        guard let document = PDFDocument(url: url) else {
            throw ParseError.couldNotOpenPDF
        }

        var fullText = ""
        for i in 0..<document.pageCount {
            guard let page = document.page(at: i) else { continue }
            if let text = page.string {
                fullText += text + "\n"
            }
        }

        guard !fullText.isEmpty else {
            throw ParseError.couldNotExtractText
        }

        return try extractData(from: fullText)
    }

    /// Parse fra ren tekst (bruges også til clipboard-paste)
    static func parseText(_ text: String) throws -> (TaxData, [ParsedField]) {
        return try extractData(from: text)
    }

    // MARK: - Private

    private static func extractData(from text: String) throws -> (TaxData, [ParsedField]) {
        var data = TaxData()
        var fields: [ParsedField] = []

        let lines = text.components(separatedBy: .newlines)

        // Strategier for at finde felter:
        // 1. "Felt XX" eller "Rubrik XX" efterfulgt af et beløb
        // 2. Kendte labels efterfulgt af beløb
        // 3. Tabelformat med feltcode i første kolonne

        for i in 0..<lines.count {
            let line = lines[i].trimmingCharacters(in: .whitespaces)

            // Match "Felt XX" patterns
            if let match = matchFelt(line: line, allLines: lines, index: i) {
                fields.append(match)
                applyField(match, to: &data)
            }

            // Match kendte labels
            if let match = matchLabel(line: line, allLines: lines, index: i) {
                fields.append(match)
                applyField(match, to: &data)
            }
        }

        // Prøv også regex-baseret matching på hele teksten
        let regexFields = matchRegex(text: text)
        for field in regexFields {
            if !fields.contains(where: { $0.feltCode == field.feltCode }) {
                fields.append(field)
                applyField(field, to: &data)
            }
        }

        return (data, fields)
    }

    private static func matchFelt(line: String, allLines: [String], index: Int) -> ParsedField? {
        // Pattern: "Felt 11" eller "Rubrik 11" eller "11 -"
        let patterns = [
            #"(?:Felt|Rubrik|felt|rubrik)\s*(\d{1,3})\s*[:\-]?\s*([\d\.,]+)"#,
            #"^(\d{1,3})\s+[\-:]\s+.+?([\d\.]+[,\d]*)\s*$"#,
        ]

        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }
            let range = NSRange(line.startIndex..., in: line)
            if let match = regex.firstMatch(in: line, range: range) {
                if let codeRange = Range(match.range(at: 1), in: line),
                   let valueRange = Range(match.range(at: 2), in: line) {
                    let code = String(line[codeRange])
                    let rawValue = String(line[valueRange])
                    if let value = DanishNumberFormatter.parse(rawValue) {
                        return ParsedField(feltCode: code, label: line, value: value, rawValue: rawValue)
                    }
                }
            }
        }

        // Check om beløbet er på næste linje
        if index + 1 < allLines.count {
            let nextLine = allLines[index + 1].trimmingCharacters(in: .whitespaces)
            let pattern = #"(?:Felt|Rubrik|felt|rubrik)\s*(\d{1,3})"#
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
            let range = NSRange(line.startIndex..., in: line)
            if let match = regex.firstMatch(in: line, range: range) {
                if let codeRange = Range(match.range(at: 1), in: line) {
                    let code = String(line[codeRange])
                    if let value = DanishNumberFormatter.parse(nextLine) {
                        return ParsedField(feltCode: code, label: line, value: value, rawValue: nextLine)
                    }
                }
            }
        }

        return nil
    }

    private static func matchLabel(line: String, allLines: [String], index: Int) -> ParsedField? {
        let labelMap: [(pattern: String, code: String)] = [
            ("lønindkomst", "11"),
            ("honorar", "12"),
            ("AM-bidrag", "16"),
            ("arbejdsmarkedsbidrag", "16"),
            ("renteindtægt", "31"),
            ("aktieudbytte", "33"),
            ("renteudgift.*pengeinstitut", "41"),
            ("renteudgift.*realkredit", "42"),
            ("befordring", "51"),
            ("fagforening", "53"),
            ("beskæftigelsesfradrag", "55"),
            ("jobfradrag", "56"),
            ("A-skat", "askat"),
            ("indeholdt skat", "askat"),
            ("B-skat", "bskat"),
        ]

        let lowered = line.lowercased()
        for (pattern, code) in labelMap {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { continue }
            let range = NSRange(lowered.startIndex..., in: lowered)
            if regex.firstMatch(in: lowered, range: range) != nil {
                // Find beløb i denne linje
                if let value = extractAmount(from: line) {
                    return ParsedField(feltCode: code, label: line, value: value, rawValue: line)
                }
                // Eller næste linje
                if index + 1 < allLines.count {
                    let nextLine = allLines[index + 1].trimmingCharacters(in: .whitespaces)
                    if let value = DanishNumberFormatter.parse(nextLine) {
                        return ParsedField(feltCode: code, label: line, value: value, rawValue: nextLine)
                    }
                }
            }
        }
        return nil
    }

    private static func matchRegex(text: String) -> [ParsedField] {
        var fields: [ParsedField] = []

        // Bred regex: tal med feltcode context
        let pattern = #"(?:felt|rubrik|Felt|Rubrik)\s*(\d{1,3})\s*[:\-\s]*.*?([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .dotMatchesLineSeparators) else {
            return fields
        }

        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)

        for match in matches {
            if let codeRange = Range(match.range(at: 1), in: text),
               let valueRange = Range(match.range(at: 2), in: text) {
                let code = String(text[codeRange])
                let rawValue = String(text[valueRange])
                if let value = DanishNumberFormatter.parse(rawValue) {
                    fields.append(ParsedField(feltCode: code, label: "", value: value, rawValue: rawValue))
                }
            }
        }

        return fields
    }

    private static func extractAmount(from line: String) -> Double? {
        // Find det sidste tal i linjen (beløbet er typisk til højre)
        let pattern = #"([\d]{1,3}(?:\.[\d]{3})*(?:,\d{1,2})?)\s*(?:kr\.?|DKK)?\s*$"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let range = NSRange(line.startIndex..., in: line)
        if let match = regex.firstMatch(in: line, range: range),
           let valueRange = Range(match.range(at: 1), in: line) {
            return DanishNumberFormatter.parse(String(line[valueRange]))
        }

        // Fallback: find et vilkårligt stort tal i linjen
        let broadPattern = #"(\d{1,3}(?:\.\d{3})+(?:,\d{1,2})?)"#
        guard let broadRegex = try? NSRegularExpression(pattern: broadPattern) else { return nil }
        if let match = broadRegex.firstMatch(in: line, range: range),
           let valueRange = Range(match.range(at: 1), in: line) {
            return DanishNumberFormatter.parse(String(line[valueRange]))
        }

        return nil
    }

    private static func applyField(_ field: ParsedField, to data: inout TaxData) {
        switch field.feltCode {
        case "11": data.felt11_loenindkomst = field.value
        case "12": data.felt12_honorarer = field.value
        case "13": data.felt13_jubilaeumsgratiale = field.value
        case "14": data.felt14_personalegoder = field.value
        case "15": data.felt15_aIndkomstUdenAM = field.value
        case "16": data.felt16_amBidrag = field.value
        case "31": data.felt31_renteindtaegter = field.value
        case "33": data.felt33_aktieudbytter = field.value
        case "41": data.felt41_renteudgifterBank = field.value
        case "42": data.felt42_renteudgifterRealkredit = field.value
        case "51": data.felt51_befordring = field.value
        case "52": data.felt52_oevrigeFradrag = field.value
        case "53": data.felt53_fagforening = field.value
        case "55": data.felt55_beskaeftigelsesfradrag = field.value
        case "56": data.felt56_jobfradrag = field.value
        case "askat": data.betaltASkat = field.value
        case "bskat": data.betaltBSkat = field.value
        default: break
        }
    }
}
