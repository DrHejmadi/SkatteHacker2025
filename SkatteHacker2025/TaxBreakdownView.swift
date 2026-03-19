import SwiftUI

struct TaxBreakdownView: View {
    let data: TaxData
    let result: TaxCalculator.TaxResult

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Label("Komplet skatteberegning 2025", systemImage: "list.bullet.rectangle")
                .font(.headline)

            // Satser
            GroupBox("Anvendte satser") {
                VStack(spacing: 4) {
                    satsRow("AM-bidrag", "\(String(format: "%.1f", result.skatSatser.amBidragPct))%")
                    satsRow("Bundskat", "\(String(format: "%.2f", result.skatSatser.bundskattePct))%")
                    satsRow("Topskat", "\(String(format: "%.1f", result.skatSatser.topskattePct))%")
                    satsRow("Kommuneskat", "\(String(format: "%.3f", result.skatSatser.kommuneskattePct))%")
                    if result.skatSatser.kirkeskattePct > 0 {
                        satsRow("Kirkeskat", "\(String(format: "%.2f", result.skatSatser.kirkeskattePct))%")
                    }
                    satsRow("Personfradrag", DanishNumberFormatter.format(TaxCalculator.personfradrag) + " kr.")
                    satsRow("Topskattgraense", DanishNumberFormatter.format(TaxCalculator.topskatGraense) + " kr.")
                    satsRow("Skatteloft", "52,07%")
                    Divider()
                    satsRow("Estimeret trækpct.", "\(String(format: "%.1f", result.skatSatser.samletTrækpct))%")
                }
            }

            // Alle parset felter
            if !data.parsetFelter.isEmpty {
                GroupBox("Alle fundne rubrikker (\(data.parsetFelter.count))") {
                    VStack(spacing: 4) {
                        ForEach(data.parsetFelter.sorted(by: { $0.key.localizedStandardCompare($1.key) == .orderedAscending }), id: \.key) { key, value in
                            HStack {
                                Text("Rubrik \(key)").font(.caption).foregroundColor(.secondary)
                                Spacer()
                                Text(DanishNumberFormatter.format(value) + " kr.").font(.caption)
                            }
                        }
                    }
                }
            }

            // Metadata
            if !data.kommunenavn.isEmpty || data.antalArbejdsgivere > 0 {
                GroupBox("Metadata") {
                    VStack(spacing: 4) {
                        if !data.kommunenavn.isEmpty {
                            satsRow("Kommune", data.kommunenavn)
                        }
                        satsRow("Arbejdsgivere fundet", "\(data.antalArbejdsgivere)")
                        satsRow("Skattear", "\(data.skatteaar)")
                    }
                }
            }

            // Disclaimer
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Vigtig information", systemImage: "exclamationmark.triangle")
                        .font(.subheadline).fontWeight(.semibold)
                    Text("Beregningen er et estimat og kan afvige fra den officielle aarsopgoerelse pga.:")
                        .font(.caption)
                    VStack(alignment: .leading, spacing: 4) {
                        bulletPoint("Aegtefaelleoverfoersel af personfradrag")
                        bulletPoint("Rentefordeling mellem aegtefaeller")
                        bulletPoint("Procenttillaeg eller -godtgoerelse")
                        bulletPoint("Saerregel for negativ kapitalindkomst")
                        bulletPoint("Eventuelle fejl i PDF-parsing")
                    }
                }
            }
        }
        .padding()
    }

    // MARK: - Helper Views

    private func satsRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.caption)
            Spacer()
            Text(value).font(.caption).fontWeight(.medium)
        }
    }

    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Text("\u{2022}").font(.caption)
            Text(text).font(.caption).foregroundColor(.secondary)
        }
    }
}
