import SwiftUI

struct ManualInputView: View {
    @Binding var taxData: TaxData

    var body: some View {
        VStack(spacing: 20) {
            // Indkomst
            sectionView(title: "Indkomst", icon: "banknote") {
                fieldRow("Felt 11: Lønindkomst", value: $taxData.felt11_loenindkomst, help: "Din samlede lønindkomst før AM-bidrag")
                fieldRow("Felt 12: Honorarer", value: $taxData.felt12_honorarer)
                fieldRow("Felt 14: Personalegoder", value: $taxData.felt14_personalegoder)
                fieldRow("Felt 16: AM-bidrag", value: $taxData.felt16_amBidrag, help: "Normalt 8% af lønindkomst. Lad stå på 0 for auto-beregning")
            }

            // Kapitalindkomst
            sectionView(title: "Kapitalindkomst", icon: "chart.line.uptrend.xyaxis") {
                fieldRow("Felt 31: Renteindtægter", value: $taxData.felt31_renteindtaegter)
                fieldRow("Felt 33: Aktieudbytter", value: $taxData.felt33_aktieudbytter)
                fieldRow("Felt 41: Renteudg. bank", value: $taxData.felt41_renteudgifterBank)
                fieldRow("Felt 42: Renteudg. realkredit", value: $taxData.felt42_renteudgifterRealkredit)
            }

            // Fradrag
            sectionView(title: "Fradrag", icon: "minus.circle") {
                fieldRow("Felt 51: Befordringsfradrag", value: $taxData.felt51_befordring)
                fieldRow("Felt 52: Øvrige fradrag", value: $taxData.felt52_oevrigeFradrag)
                fieldRow("Felt 53: Fagforening", value: $taxData.felt53_fagforening)
            }

            // Betalt skat
            sectionView(title: "Betalt skat", icon: "building.columns") {
                fieldRow("Betalt A-skat", value: $taxData.betaltASkat, help: "Samlet indeholdt kildeskat for året")
                fieldRow("Betalt B-skat", value: $taxData.betaltBSkat)
            }

            // Kommune
            sectionView(title: "Kommuneskat", icon: "mappin.and.ellipse") {
                HStack {
                    Text("Kommuneskat %")
                        .font(.subheadline)
                    Spacer()
                    TextField("25.068", value: $taxData.kommuneskattePct, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                        .multilineTextAlignment(.trailing)
                }

                HStack {
                    Text("Kirkeskat %")
                        .font(.subheadline)
                    Spacer()
                    TextField("0.0", value: $taxData.kirkeskattePct, format: .number)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 100)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                        .multilineTextAlignment(.trailing)
                }

                Text("Find din kommunes skattesats på skat.dk")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Components

    private func sectionView<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(.primary)

            VStack(spacing: 8) {
                content()
            }
            .padding(12)
            .background(Color.systemGray6)
            .cornerRadius(10)
        }
    }

    private func fieldRow(_ label: String, value: Binding<Double>, help: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                    .font(.subheadline)
                    .lineLimit(1)
                Spacer()
                CurrencyTextField(value: value)
                    .frame(width: 130)
            }
            if let help = help {
                Text(help)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
        }
    }
}

// MARK: - Currency TextField

struct CurrencyTextField: View {
    @Binding var value: Double
    @State private var text: String = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("0", text: $text)
            .textFieldStyle(.roundedBorder)
            #if os(iOS)
            .keyboardType(.decimalPad)
            #endif
            .multilineTextAlignment(.trailing)
            .focused($isFocused)
            .onAppear {
                text = value == 0 ? "" : DanishNumberFormatter.format(value, includeCurrency: false)
            }
            .onChange(of: isFocused) { _, focused in
                if !focused {
                    // Parse on blur
                    if let parsed = DanishNumberFormatter.parse(text) {
                        value = parsed
                        text = DanishNumberFormatter.format(parsed, includeCurrency: false)
                    } else if text.isEmpty {
                        value = 0
                    }
                } else {
                    // Show raw number when editing
                    if value != 0 {
                        text = String(Int(value))
                    }
                }
            }
    }
}

#if !os(macOS)
extension Color {
    static let systemGray6 = Color(UIColor.systemGray6)
}
#else
extension Color {
    static let systemGray6 = Color(NSColor.controlBackgroundColor)
}
#endif

#Preview {
    ScrollView {
        ManualInputView(taxData: .constant(TaxData()))
    }
}
