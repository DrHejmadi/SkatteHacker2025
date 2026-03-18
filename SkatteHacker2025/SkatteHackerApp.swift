import SwiftUI

@main
struct SkatteHackerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        #if os(macOS)
        .windowStyle(.titleBar)
        .defaultSize(width: 700, height: 900)
        #endif
    }
}
