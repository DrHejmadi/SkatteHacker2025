import Foundation

/// Håndterer danske talformater: "450.000,00" → 450000.0
enum DanishNumberFormatter {

    /// Parse dansk talformat til Double
    /// Håndterer: "450.000,00", "450.000", "1.234,56", "1234", "1234,56"
    static func parse(_ string: String) -> Double? {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        // Fjern evt. "kr", "kr.", "DKK" suffix
        var cleaned = trimmed
            .replacingOccurrences(of: "kr.", with: "")
            .replacingOccurrences(of: "kr", with: "")
            .replacingOccurrences(of: "DKK", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Fjern tusindtalsseparator (punktum i dansk format)
        // Men behold komma som decimal
        // Strategi: Hvis der er komma, er alt efter komma decimaler
        // og punktummer er tusindtalsseparatorer
        if cleaned.contains(",") {
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            cleaned = cleaned.replacingOccurrences(of: ",", with: ".")
        } else if cleaned.filter({ $0 == "." }).count > 1 {
            // Flere punktummer = tusindtalsseparatorer
            cleaned = cleaned.replacingOccurrences(of: ".", with: "")
        } else if cleaned.contains(".") {
            // Ét punktum: check om det er tusindtalsseparator
            // Hvis der er 3 cifre efter punktum og intet efter, er det tusind-separator
            let parts = cleaned.split(separator: ".")
            if parts.count == 2 && parts[1].count == 3 && parts[1].allSatisfy({ $0.isNumber }) {
                // "450.000" → 450000
                cleaned = cleaned.replacingOccurrences(of: ".", with: "")
            }
            // Ellers er det allerede decimal-format
        }

        // Haandter negativt fortegn (baade leading "-1234" og trailing "1234-")
        var isNegative = false
        if cleaned.hasPrefix("-") {
            isNegative = true
            cleaned = String(cleaned.dropFirst())
        } else if cleaned.hasSuffix("-") {
            isNegative = true
            cleaned = String(cleaned.dropLast())
        }

        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Double(cleaned) else { return nil }
        return isNegative ? -value : value
    }

    // MARK: - Formatting

    private static let danishFormatter: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = "."
        f.decimalSeparator = ","
        f.maximumFractionDigits = 0
        f.minimumFractionDigits = 0
        return f
    }()

    /// Formater et tal til dansk visning: "450.000 kr"
    static func format(_ value: Double, includeCurrency: Bool = true) -> String {
        let formatted = danishFormatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return includeCurrency ? "\(formatted) kr" : formatted
    }

    /// Formater med fortegn og farve-indikation
    static func formatResult(_ value: Double) -> String {
        let prefix = value >= 0 ? "+" : ""
        return "\(prefix)\(format(value))"
    }
}
