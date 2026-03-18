import SwiftUI

struct TaxBreakdownView: View {
    let result: TaxCalculator.TaxResult

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Skatteberegning", systemImage: "list.bullet.rectangle")
                .font(.headline)

            VStack(spacing: 0) {
                breakdownRow("Personlig indkomst (efter AM)", value: result.personligIndkomstEfterAM)
                breakdownRow("Skattepligtig indkomst", value: result.skattepligtigIndkomst)

                Divider().padding(.vertical, 6)

                breakdownRow("AM-bidrag (8%)", value: result.amBidrag, style: .tax)
                breakdownRow("Bundskat (12,09%)", value: result.bundskat, style: .tax)

                if result.topskat > 0 {
                    breakdownRow("Topskat (15%)", value: result.topskat, style: .tax)
                }

                breakdownRow("Kommuneskat", value: result.kommuneskat, style: .tax)

                if result.kirkeskat > 0 {
                    breakdownRow("Kirkeskat", value: result.kirkeskat, style: .tax)
                }

                Divider().padding(.vertical, 6)

                breakdownRow("Samlet beregnet skat", value: result.samletBeregnetSkat, style: .total)

                Divider().padding(.vertical, 6)

                breakdownRow("Betalt A-skat + B-skat", value: result.betaltSkat, style: .paid)
                breakdownRow("Beskæftigelsesfradrag", value: result.beskaeftigelsesfradrag, style: .deduction)
                breakdownRow("Jobfradrag", value: result.jobfradrag, style: .deduction)

                Divider().padding(.vertical, 6)

                breakdownRow(
                    result.erGroen ? "Overskud (penge tilbage)" : "Underskud (restskat)",
                    value: result.resultat,
                    style: result.erGroen ? .positive : .negative
                )
            }
            .padding(12)
            .background(Color.systemGray6)
            .cornerRadius(10)
        }
        .padding(.horizontal)
    }

    enum RowStyle {
        case normal, tax, total, paid, deduction, positive, negative
    }

    private func breakdownRow(_ label: String, value: Double, style: RowStyle = .normal) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .fontWeight(style == .total || style == .positive || style == .negative ? .bold : .regular)
                .foregroundStyle(foregroundColor(for: style))

            Spacer()

            Text(DanishNumberFormatter.format(value))
                .font(.subheadline)
                .fontWeight(style == .total || style == .positive || style == .negative ? .bold : .medium)
                .foregroundStyle(foregroundColor(for: style))
        }
        .padding(.vertical, 3)
    }

    private func foregroundColor(for style: RowStyle) -> Color {
        switch style {
        case .normal: return .primary
        case .tax: return .red.opacity(0.8)
        case .total: return .primary
        case .paid: return .blue
        case .deduction: return .green.opacity(0.8)
        case .positive: return .green
        case .negative: return .red
        }
    }
}

#Preview {
    let sampleResult = TaxCalculator.TaxResult(
        amBidrag: 36000,
        personligIndkomstEfterAM: 414000,
        skattepligtigIndkomst: 370000,
        beskaeftigelsesfradrag: 45100,
        jobfradrag: 2900,
        bundskat: 44100,
        topskat: 0,
        kommuneskat: 80300,
        kirkeskat: 2800,
        samletBeregnetSkat: 163200,
        betaltSkat: 170000,
        resultat: 6800,
        erGroen: true
    )

    ScrollView {
        TaxBreakdownView(result: sampleResult)
    }
}
