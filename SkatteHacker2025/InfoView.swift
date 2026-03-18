import SwiftUI

struct InfoView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "building.columns.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.blue)

                        Text("Skatte-Hacker 2025")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Estimer dit skattemellemværende")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top)

                    // Sådan gør du
                    infoSection(title: "Sådan bruger du appen", icon: "list.number") {
                        step(1, "Log ind på skat.dk med MitID")
                        step(2, "Gå til TastSelv > Skatteoplysninger")
                        step(3, "Download PDF-eksporten af dine skatteoplysninger for 2025")
                        step(4, "Åbn PDF'en i denne app (træk den ind eller vælg filen)")
                        step(5, "Appen udtrækker automatisk dine tal og estimerer dit resultat")
                    }

                    // Privatliv
                    infoSection(title: "Privatliv & sikkerhed", icon: "lock.shield.fill") {
                        bulletPoint("Alle beregninger foregår 100% lokalt på din enhed")
                        bulletPoint("Ingen data sendes til nogen server")
                        bulletPoint("Appen kræver ikke netværksadgang")
                        bulletPoint("Dine skatteoplysninger forlader aldrig din telefon/computer")
                    }

                    // Vigtige begrænsninger
                    infoSection(title: "Begrænsninger", icon: "exclamationmark.triangle.fill") {
                        bulletPoint("Dette er et ESTIMAT – ikke en officiel beregning")
                        bulletPoint("Ægtefællefordeling er ikke medregnet")
                        bulletPoint("Aktieindkomst beskattes separat og er forenklet her")
                        bulletPoint("Særlige fradrag og tillæg kan mangle")
                        bulletPoint("Brug altid Skats officielle beregner for det præcise tal")
                    }

                    // Satser
                    infoSection(title: "Skattestatser 2025", icon: "percent") {
                        rateRow("AM-bidrag", "8,0%")
                        rateRow("Bundskat", "12,09%")
                        rateRow("Topskat", "15,0%")
                        rateRow("Topskatgrænse", "588.900 kr")
                        rateRow("Personfradrag", "49.700 kr")
                        rateRow("Skatteloft", "52,07%")
                        rateRow("Beskæftigelsesfradrag", "10,65% (max 45.100 kr)")
                    }

                    Text("Version 1.0")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.bottom)
                }
                .padding(.horizontal)
            }
            .navigationTitle("Om appen")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button("Luk") { dismiss() }
                }
            }
        }
    }

    private func infoSection<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.headline)

            VStack(alignment: .leading, spacing: 6) {
                content()
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.systemGray6)
            .cornerRadius(10)
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(Circle().fill(.blue))

            Text(text)
                .font(.subheadline)
        }
    }

    private func bulletPoint(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
                .foregroundStyle(.secondary)
            Text(text)
                .font(.subheadline)
        }
    }

    private func rateRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
            Spacer()
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    InfoView()
}
