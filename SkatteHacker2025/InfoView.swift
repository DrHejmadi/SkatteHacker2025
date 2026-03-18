import SwiftUI

struct InfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                GroupBox {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("SkatteHacker 2025", systemImage: "doc.text.magnifyingglass")
                            .font(.title2).fontWeight(.bold)
                        Text("Estimerer dit aarsresultat for 2025 baseret paa Skatteoplysninger fra skat.dk")
                            .font(.subheadline).foregroundColor(.secondary)
                    }
                }

                GroupBox("Saadan bruger du appen") {
                    VStack(alignment: .leading, spacing: 12) {
                        step(1, "Log ind paa skat.dk med MitID")
                        step(2, "Gaa til TastSelv > Skatteoplysninger 2025")
                        step(3, "Download PDF-dokumentet")
                        step(4, "Importer PDF'en i denne app")
                        step(5, "Se dit estimerede resultat (groen/roed)")
                    }
                }

                GroupBox("Privatliv og sikkerhed") {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Alle data behandles lokalt", systemImage: "lock.shield")
                            .font(.subheadline).fontWeight(.medium)
                        Text("Dine skatteoplysninger forlader aldrig din enhed. Der sendes ingen data til servere. Appen fungerer helt offline efter installation.")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }

                GroupBox("Skattesatser 2025 (officielle)") {
                    VStack(spacing: 4) {
                        satsRow("AM-bidrag", "8,0%")
                        satsRow("Bundskat", "12,01%")
                        satsRow("Topskat (over 611.800 kr.)", "15,0%")
                        satsRow("Kommuneskat (gns.)", "25,068%")
                        satsRow("Skatteloft", "52,07%")
                        satsRow("Personfradrag", "51.600 kr.")
                        satsRow("Beskaeftigelsesfradrag", "12,30% max 55.600 kr.")
                        satsRow("Jobfradrag", "4,50% over 224.500 kr, max 2.900 kr.")
                        satsRow("Aktieskat lav", "27% op til 63.300 kr.")
                        satsRow("Aktieskat hoej", "42% over 63.300 kr.")
                    }
                }

                GroupBox("Begraensninger") {
                    VStack(alignment: .leading, spacing: 6) {
                        limitation("Aegtefaelleberegning kraever begge parters data")
                        limitation("Procenttillaeg/-godtgoerelse beregnes ikke")
                        limitation("Udenlandsk indkomst kan have saerregler")
                        limitation("PDF-parsing kan misse felter afhaengigt af format")
                        limitation("Virksomhedsordningen haandteres ikke fuldt ud")
                    }
                }

                Text("Version 2.0 \u{2022} Udviklet med Claude")
                    .font(.caption2).foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding()
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption).fontWeight(.bold)
                .frame(width: 24, height: 24)
                .background(Circle().fill(Color.accentColor))
                .foregroundColor(.white)
            Text(text).font(.subheadline)
        }
    }

    private func satsRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.caption)
            Spacer()
            Text(value).font(.caption).fontWeight(.medium)
        }
    }

    private func limitation(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Image(systemName: "exclamationmark.triangle").font(.caption2).foregroundColor(.orange)
            Text(text).font(.caption).foregroundColor(.secondary)
        }
    }
}
