import SwiftUI

struct ResultView: View {
    let result: TaxCalculator.TaxResult
    let taxData: TaxData

    var body: some View {
        VStack(spacing: 20) {
            // Stort resultat
            resultCard

            // Disclaimer
            disclaimerView

            // Ægtefælle-advarsel
            partnerWarning
        }
        .padding(.horizontal)
    }

    private var resultCard: some View {
        VStack(spacing: 16) {
            // Ikon
            Image(systemName: result.erGroen ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundStyle(result.erGroen ? .green : .red)

            // Beløb
            VStack(spacing: 4) {
                Text(result.erGroen ? "Estimeret overskud" : "Estimeret restskat")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(DanishNumberFormatter.format(abs(result.resultat)))
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundStyle(result.erGroen ? .green : .red)
            }

            // Sammenligning
            HStack(spacing: 30) {
                VStack {
                    Text("Betalt skat")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(DanishNumberFormatter.format(result.betaltSkat))
                        .font(.callout)
                        .fontWeight(.semibold)
                }

                Image(systemName: "arrow.right")
                    .foregroundStyle(.secondary)

                VStack {
                    Text("Beregnet skat")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(DanishNumberFormatter.format(result.samletBeregnetSkat))
                        .font(.callout)
                        .fontWeight(.semibold)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(result.erGroen ? Color.green.opacity(0.08) : Color.red.opacity(0.08))
        )
    }

    private var disclaimerView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Vigtigt", systemImage: "info.circle.fill")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.orange)

            Text("Dette er et estimat baseret på de indtastede oplysninger. Den officielle beregning fra Skattestyrelsen kan afvige pga. andre indkomstforhold, fradrag, eller korrektioner.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Text("Brug Skats officielle beregner for et præcist resultat.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color.orange.opacity(0.06))
        .cornerRadius(10)
    }

    private var partnerWarning: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Ægtefæller", systemImage: "person.2.fill")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.blue)

            Text("Beregningen er foretaget individuelt. Overførsel af uudnyttede personfradrag og rentefordeling mellem ægtefæller er IKKE medregnet. Det kan påvirke resultatet markant.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .background(Color.blue.opacity(0.06))
        .cornerRadius(10)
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
        ResultView(result: sampleResult, taxData: TaxData())
    }
}
