import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var taxData = TaxData()
    @State private var result: TaxCalculator.TaxResult?
    @State private var parsedFields: [PDFParser.ParsedField] = []
    @State private var showingFilePicker = false
    @State private var parseError: String?
    @State private var showingInfo = false
    @State private var activeTab: Tab = .input

    enum Tab: String, CaseIterable {
        case input = "Indtast"
        case result = "Resultat"
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                headerView

                // Tab selector
                Picker("", selection: $activeTab) {
                    ForEach(Tab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                // Content
                ScrollView {
                    switch activeTab {
                    case .input:
                        inputContent
                    case .result:
                        resultContent
                    }
                }
            }
            .navigationTitle("Skatte-Hacker 2025")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Button {
                        showingInfo = true
                    } label: {
                        Image(systemName: "info.circle")
                    }
                }
            }
            .sheet(isPresented: $showingInfo) {
                InfoView()
            }
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [UTType.pdf],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
    }

    // MARK: - Header

    private var headerView: some View {
        VStack(spacing: 8) {
            if let result = result {
                resultBanner(result: result)
            } else {
                Text("Estimer din skat for 2025")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    private func resultBanner(result: TaxCalculator.TaxResult) -> some View {
        VStack(spacing: 4) {
            Text(result.erGroen ? "PENGE TILBAGE" : "RESTSKAT")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundStyle(.white.opacity(0.9))

            Text(DanishNumberFormatter.formatResult(result.resultat))
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(result.erGroen ? Color.green : Color.red)
    }

    // MARK: - Input Content

    private var inputContent: some View {
        VStack(spacing: 16) {
            // Import knapper
            importSection

            // Fejlmeddelelse
            if let error = parseError {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.yellow)
                    Text(error)
                        .font(.caption)
                }
                .padding(10)
                .background(Color.yellow.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            }

            // Parsed fields oversigt
            if !parsedFields.isEmpty {
                parsedFieldsSection
            }

            // Manuel input
            ManualInputView(taxData: $taxData)

            // Beregn knap
            Button {
                withAnimation {
                    result = TaxCalculator.beregn(data: taxData)
                    activeTab = .result
                }
            } label: {
                Label("Beregn skat", systemImage: "function")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }

    private var importSection: some View {
        VStack(spacing: 10) {
            #if os(macOS)
            PDFDropView { url in
                importPDF(url: url)
            }
            .frame(height: 100)
            .padding(.horizontal)
            #endif

            Button {
                showingFilePicker = true
            } label: {
                Label("Vælg Skatteoplysninger PDF", systemImage: "doc.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal)

            Button {
                pasteFromClipboard()
            } label: {
                Label("Indsæt fra udklipsholder", systemImage: "doc.on.clipboard")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .padding(.horizontal)
        }
        .padding(.top, 8)
    }

    private var parsedFieldsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text("Fundet \(parsedFields.count) felter i PDF")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .padding(.horizontal)

            ForEach(parsedFields, id: \.feltCode) { field in
                HStack {
                    Text("Felt \(field.feltCode)")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundStyle(.secondary)
                        .frame(width: 60, alignment: .leading)
                    Text(DanishNumberFormatter.format(field.value))
                        .font(.caption)
                        .fontWeight(.semibold)
                    Spacer()
                    Text(field.rawValue)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
        .background(Color.green.opacity(0.05))
        .cornerRadius(10)
        .padding(.horizontal)
    }

    // MARK: - Result Content

    private var resultContent: some View {
        VStack(spacing: 16) {
            if let result = result {
                ResultView(result: result, taxData: taxData)
                TaxBreakdownView(result: result)
            } else {
                ContentUnavailableView(
                    "Ingen beregning endnu",
                    systemImage: "chart.bar.doc.horizontal",
                    description: Text("Udfyld dine skatteoplysninger og tryk 'Beregn skat'")
                )
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Actions

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            // Request access for sandboxed apps
            guard url.startAccessingSecurityScopedResource() else {
                parseError = "Ingen adgang til filen"
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }
            importPDF(url: url)
        case .failure(let error):
            parseError = error.localizedDescription
        }
    }

    private func importPDF(url: URL) {
        do {
            let (data, fields) = try PDFParser.parse(url: url)
            withAnimation {
                self.taxData = data
                self.parsedFields = fields
                self.parseError = nil
                self.result = TaxCalculator.beregn(data: data)
            }
        } catch {
            parseError = error.localizedDescription
        }
    }

    private func pasteFromClipboard() {
        #if os(macOS)
        guard let text = NSPasteboard.general.string(forType: .string) else {
            parseError = "Udklipsholderen er tom"
            return
        }
        #else
        guard let text = UIPasteboard.general.string else {
            parseError = "Udklipsholderen er tom"
            return
        }
        #endif

        do {
            let (data, fields) = try PDFParser.parseText(text)
            withAnimation {
                self.taxData = data
                self.parsedFields = fields
                self.parseError = nil
                self.result = TaxCalculator.beregn(data: data)
            }
        } catch {
            parseError = error.localizedDescription
        }
    }
}

#Preview {
    ContentView()
}
