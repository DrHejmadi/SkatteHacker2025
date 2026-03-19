import SwiftUI
import PDFKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var taxData: TaxData?
    @State private var taxResult: TaxCalculator.TaxResult?
    @State private var parseResult: PDFParser.ParseResult?
    @State private var errorMessage: String?
    @State private var isLoading = false
    @State private var showFileImporter = false
    @State private var selectedTab = 0
    @Environment(\.scenePhase) private var scenePhase  // Fix #3: Security

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let result = taxResult {
                    ResultBanner(result: result)
                }

                Picker("Visning", selection: $selectedTab) {
                    Text("Import").tag(0)
                    Text("Analyse").tag(1)
                    Text("Detaljer").tag(2)
                    Text("Info").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top, 8)

                Group {
                    switch selectedTab {
                    case 0: importTab
                    case 1: analyseTab
                    case 2: detaljerTab
                    default: InfoView()
                    }
                }
            }
            .navigationTitle("SkatteHacker 2025")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [UTType.pdf],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
            // Fix #3: Clear sensitive data when app backgrounds
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background {
                    parseResult = nil  // May contain CPR in rawText/unknownLines
                }
            }
        }
    }

    // MARK: - Import Tab

    private var importTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                if taxData == nil { welcomeCard }
                importButtons

                if let error = errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
                        Text(error).font(.subheadline)
                        Spacer()
                    }
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.orange.opacity(0.1)))
                }

                if let result = parseResult {
                    parsedDataCard(result)
                }
                if let result = parseResult, !result.unknownLines.isEmpty {
                    unknownLinesCard(result.unknownLines)
                }
                if let result = taxResult, !result.noter.isEmpty {
                    warningsCard(result.noter)
                }
            }
            .padding()
        }
    }

    private var welcomeCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48)).foregroundColor(.accentColor)
            Text("Importer dit Skatteoplysninger-dokument")
                .font(.headline).multilineTextAlignment(.center)
            Text("Download PDF'en fra skat.dk/TastSelv under \"Skatteoplysninger\" og importer den her. Alle data behandles lokalt.")
                .font(.subheadline).foregroundColor(.secondary).multilineTextAlignment(.center)
        }
        .padding(24)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.accentColor.opacity(0.05)))
    }

    private var importButtons: some View {
        VStack(spacing: 12) {
            Button { showFileImporter = true } label: {
                Label("Importer Skatteoplysninger PDF", systemImage: "doc.badge.plus")
                    .font(.headline).frame(maxWidth: .infinity).padding()
                    .background(Color.accentColor).foregroundColor(.white).cornerRadius(12)
            }
            #if os(macOS)
            PDFDropView { url in loadPDF(url: url) }.frame(height: 80)
            #endif
            Button { pasteFromClipboard() } label: {
                Label("Indsaet fra udklipsholder", systemImage: "doc.on.clipboard")
                    .font(.subheadline).frame(maxWidth: .infinity).padding(12)
                    .background(Color.secondary.opacity(0.1)).foregroundColor(.primary).cornerRadius(10)
            }
        }
    }

    // Fix #7: Confidence indicator with icon (not color-only)
    private func parsedDataCard(_ result: PDFParser.ParseResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                Text("\(result.fieldCount) felter fundet i \(result.pageCount) sider").font(.headline)
                Spacer()
            }
            Divider()
            ForEach(result.fields) { field in
                HStack {
                    VStack(alignment: .leading) {
                        Text("Rubrik \(field.feltCode)").font(.caption).foregroundColor(.secondary)
                        Text(field.label).font(.subheadline)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(DanishNumberFormatter.format(field.value) + " kr.")
                            .font(.subheadline).fontWeight(.medium)
                        HStack(spacing: 2) {
                            Image(systemName: field.confidence == .high ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                                .font(.caption2)
                            Text(field.confidence.rawValue).font(.caption2)
                        }
                        .foregroundColor(field.confidence == .high ? .green : .orange)
                        .accessibilityLabel("Sikkerhed: \(field.confidence.rawValue)")
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
    }

    private func unknownLinesCard(_ lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "questionmark.circle").foregroundColor(.orange)
                Text("Ikke-kategoriserede linjer").font(.headline)
            }
            ForEach(lines.prefix(10), id: \.self) { line in
                Text(line).font(.caption).foregroundColor(.secondary).lineLimit(2)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.orange.opacity(0.05)))
    }

    private func warningsCard(_ noter: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "info.circle.fill").foregroundColor(.blue)
                Text("Bemaerkninger").font(.headline)
            }
            ForEach(noter, id: \.self) { note in
                HStack(alignment: .top) { Text("\u{2022}"); Text(note).font(.caption) }
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.blue.opacity(0.05)))
    }

    // MARK: - Analyse Tab

    private var analyseTab: some View {
        ScrollView {
            if let data = taxData, let result = taxResult {
                AnalyseView(data: data, result: result)
            } else {
                placeholder("chart.bar.doc.horizontal", "Importer Skatteoplysninger for at se analysen")
            }
        }
    }

    // MARK: - Detaljer Tab

    private var detaljerTab: some View {
        ScrollView {
            if let data = taxData, let result = taxResult {
                TaxBreakdownView(data: data, result: result)
            } else {
                placeholder("list.bullet.rectangle", "Importer Skatteoplysninger for at se detaljer")
            }
        }
    }

    private func placeholder(_ icon: String, _ text: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: icon).font(.system(size: 48)).foregroundColor(.secondary)
            Text(text).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity).padding(.top, 100)
    }

    // MARK: - Actions

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            loadPDF(url: url)
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
    }

    // Fix #15: Use Swift concurrency instead of DispatchQueue
    // Fix #4: Clean up temp PDF after parsing
    private func loadPDF(url: URL) {
        isLoading = true
        errorMessage = nil
        Task {
            let accessing = url.startAccessingSecurityScopedResource()
            do {
                let result = try await Task.detached {
                    try PDFParser.parse(url: url)
                }.value
                let taxResult = TaxCalculator.beregn(data: result.taxData)
                self.parseResult = result
                self.taxData = result.taxData
                self.taxResult = taxResult
                self.isLoading = false
                self.selectedTab = 1
            } catch {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
            if accessing { url.stopAccessingSecurityScopedResource() }
            // Fix #4: Clean up temp PDF file after parsing
            try? FileManager.default.removeItem(at: url)
        }
    }

    private func pasteFromClipboard() {
        #if os(macOS)
        guard let text = NSPasteboard.general.string(forType: .string) else {
            errorMessage = "Ingen tekst i udklipsholderen"; return
        }
        #else
        guard let text = UIPasteboard.general.string else {
            errorMessage = "Ingen tekst i udklipsholderen"; return
        }
        #endif
        do {
            let result = try PDFParser.parseText(text)
            let taxResult = TaxCalculator.beregn(data: result.taxData)
            self.parseResult = result
            self.taxData = result.taxData
            self.taxResult = taxResult
            self.selectedTab = 1
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

// MARK: - ResultBanner

struct ResultBanner: View {
    let result: TaxCalculator.TaxResult
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: result.erGroen ? "arrow.down.circle.fill" : "arrow.up.circle.fill")
                .font(.system(size: 32))
            VStack(alignment: .leading, spacing: 2) {
                Text(result.erGroen ? "Penge tilbage" : "Restskat")
                    .font(.subheadline).fontWeight(.medium)
                Text("\(DanishNumberFormatter.format(abs(result.resultat))) kr.")
                    .font(.title).fontWeight(.bold)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("Estimat").font(.caption2).foregroundColor(.white.opacity(0.8))
                Text("Skattear 2025").font(.caption).foregroundColor(.white.opacity(0.8))
            }
        }
        .foregroundColor(.white)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(result.erGroen
                    ? LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                    : LinearGradient(colors: [.red, .red.opacity(0.8)], startPoint: .leading, endPoint: .trailing))
        )
        .padding(.horizontal)
        .padding(.top, 8)
        // Fix #5: VoiceOver accessibility for green/red banner
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            result.erGroen
                ? "Du faar \(DanishNumberFormatter.format(abs(result.resultat), includeCurrency: false)) kroner tilbage. Estimat for skatteaar 2025."
                : "Du skylder \(DanishNumberFormatter.format(abs(result.resultat), includeCurrency: false)) kroner i restskat. Estimat for skatteaar 2025."
        )
    }
}

// MARK: - AnalyseView

struct AnalyseView: View {
    let data: TaxData
    let result: TaxCalculator.TaxResult

    var body: some View {
        VStack(spacing: 16) {
            sectionCard(title: "Indkomst", icon: "banknote", color: .green) {
                row("Bruttoindkomst (foer AM)", result.bruttoIndkomst)
                row("AM-bidrag (8%)", -result.amBidrag)
                row("Personlig indkomst efter AM", result.personligIndkomstEfterAM, bold: true)
                if result.nettoKapitalindkomst != 0 {
                    Divider()
                    row("Netto kapitalindkomst", result.nettoKapitalindkomst,
                        color: result.nettoKapitalindkomst >= 0 ? .green : .red)
                }
            }

            sectionCard(title: "Fradrag", icon: "minus.circle", color: .blue) {
                if result.beskaeftigelsesfradrag > 0 { row("Beskaeftigelsesfradrag", result.beskaeftigelsesfradrag) }
                if result.jobfradrag > 0 { row("Jobfradrag", result.jobfradrag) }
                if data.rubrik50_befordring > 0 { row("Befordringsfradrag", data.rubrik50_befordring) }
                if data.rubrik51_akasse > 0 { row("A-kasse", data.rubrik51_akasse) }
                if data.rubrik52_fagforening > 0 { row("Fagforening", data.rubrik52_fagforening) }
                if data.rubrik53_efterloensbidrag > 0 { row("Efterloensbidrag", data.rubrik53_efterloensbidrag) }
                if data.rubrik54_gaver > 0 { row("Gavefradrag", data.rubrik54_gaver) }
                if data.rubrik59_andreFradrag > 0 { row("Andre fradrag", data.rubrik59_andreFradrag) }
                Divider()
                row("Ligningsmassige fradrag i alt", result.ligningsmaessigeFradrag, bold: true)
                row("Skattepligtig indkomst", result.skattepligtigIndkomst, bold: true)
            }

            sectionCard(title: "Beregnet skat", icon: "building.columns", color: .red) {
                row("AM-bidrag", result.amBidrag)
                row("Bundskat (12,01%)", result.bundskat)
                if result.topskat > 0 { row("Topskat (15%)", result.topskat) }
                row("Kommuneskat (\(String(format: "%.2f", data.kommuneskattePct))%)", result.kommuneskat)
                if result.kirkeskat > 0 { row("Kirkeskat (\(String(format: "%.2f", data.kirkeskattePct))%)", result.kirkeskat) }
                if result.ejendomsvaerdiskat > 0 { row("Ejendomsvaerdiskat", result.ejendomsvaerdiskat) }
                if result.aktieskat > 0 { row("Aktieskat", result.aktieskat) }
                if result.skatteloftReduktion > 0 { row("Skatteloft-reduktion", -result.skatteloftReduktion, color: .green) }
                Divider()
                row("Beregnet skat i alt", result.samletBeregnetSkat, bold: true)
            }

            sectionCard(title: "Betalt skat", icon: "checkmark.circle", color: .orange) {
                if data.betaltASkat > 0 { row("Indeholdt A-skat", data.betaltASkat) }
                if data.betaltBSkat > 0 { row("Betalt B-skat", data.betaltBSkat) }
                if data.betaltAMBidrag > 0 { row("Betalt AM-bidrag", data.betaltAMBidrag) }
                if data.betaltUdbytteskat > 0 { row("Indeholdt udbytteskat", data.betaltUdbytteskat) }
                if data.betaltEjendomsvaerdiskat > 0 { row("Betalt ejendomsvaerdiskat", data.betaltEjendomsvaerdiskat) }
                Divider()
                row("Betalt skat i alt", result.samletBetaltSkat, bold: true)
            }

            // Fix #8: Resultat section with accessibility
            VStack(spacing: 8) {
                HStack { Text("RESULTAT").font(.headline); Spacer() }
                HStack { Text("Betalt skat"); Spacer(); Text(DanishNumberFormatter.format(result.samletBetaltSkat) + " kr.") }
                HStack { Text("Beregnet skat"); Spacer(); Text("- " + DanishNumberFormatter.format(result.samletBeregnetSkat) + " kr.") }
                Divider()
                HStack {
                    Text(result.erGroen ? "Du faar tilbage" : "Du skylder (restskat)")
                        .font(.title3).fontWeight(.bold)
                    Spacer()
                    Text(DanishNumberFormatter.format(abs(result.resultat)) + " kr.")
                        .font(.title3).fontWeight(.bold)
                        .foregroundColor(result.erGroen ? .green : .red)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    result.erGroen
                        ? "Du faar \(Int(abs(result.resultat))) kroner tilbage"
                        : "Du skylder \(Int(abs(result.resultat))) kroner i restskat"
                )
            }
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).fill(result.erGroen ? Color.green.opacity(0.05) : Color.red.opacity(0.05)))

            Text("Dette er et estimat. Den endelige aarsopgoerelse fra Skattestyrelsen kan afvige pga. aegtefaelleberegning, reguleringer, procenttillaeg mv.")
                .font(.caption).foregroundColor(.secondary).padding()
        }
        .padding()
    }

    // MARK: - Helper Views

    @ViewBuilder
    private func sectionCard<Content: View>(title: String, icon: String, color: Color, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).foregroundColor(color)
                Text(title).font(.headline)
            }
            content()
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
    }

    // Fix #6: Row with accessibility label for VoiceOver
    private func row(_ label: String, _ value: Double, bold: Bool = false, color: Color? = nil) -> some View {
        HStack {
            Text(label).font(bold ? .subheadline.bold() : .subheadline)
            Spacer()
            Text((value < 0 ? "- " : "") + DanishNumberFormatter.format(abs(value)) + " kr.")
                .font(bold ? .subheadline.bold() : .subheadline)
                .foregroundColor(color ?? (value < 0 ? .red : .primary))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(Int(abs(value))) kroner\(value < 0 ? ", negativ" : "")")
    }
}

#if os(iOS)
extension Color {
    static let systemGray6 = Color(UIColor.systemGray6)
}
#endif
