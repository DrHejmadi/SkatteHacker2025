import SwiftUI

#if os(macOS)
import UniformTypeIdentifiers

/// macOS drag-and-drop zone for PDF filer
struct PDFDropView: View {
    let onDrop: (URL) -> Void
    @State private var isTargeted = false

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "arrow.down.doc.fill")
                .font(.title)
                .foregroundStyle(isTargeted ? .blue : .secondary)

            Text("Træk din Skatteoplysninger PDF hertil")
                .font(.subheadline)
                .foregroundStyle(isTargeted ? .blue : .secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    isTargeted ? Color.blue : Color.secondary.opacity(0.3),
                    style: StrokeStyle(lineWidth: 2, dash: [8])
                )
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isTargeted ? Color.blue.opacity(0.05) : Color.clear)
                )
        )
        .accessibilityLabel("Traek og slip zone for Skatteoplysninger PDF")
        .accessibilityHint("Traek en PDF-fil hertil for at importere skatteoplysninger")
        .onDrop(of: [UTType.pdf, UTType.fileURL], isTargeted: $isTargeted) { providers in
            handleDrop(providers)
        }
    }

    private func handleDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }

        if provider.hasItemConformingToTypeIdentifier(UTType.pdf.identifier) {
            provider.loadFileRepresentation(forTypeIdentifier: UTType.pdf.identifier) { url, error in
                guard let url = url else { return }
                // Copy to temp location since the provided URL is temporary
                let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(url.lastPathComponent)
                try? FileManager.default.removeItem(at: tempURL)
                try? FileManager.default.copyItem(at: url, to: tempURL)
                DispatchQueue.main.async {
                    onDrop(tempURL)
                }
            }
            return true
        }

        if provider.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
            provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { data, error in
                guard let data = data as? Data,
                      let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
                DispatchQueue.main.async {
                    onDrop(url)
                }
            }
            return true
        }

        return false
    }
}
#else
// iOS stub – filepicker bruges i stedet
struct PDFDropView: View {
    let onDrop: (URL) -> Void
    var body: some View { EmptyView() }
}
#endif
