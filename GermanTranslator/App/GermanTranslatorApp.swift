import SwiftUI

@main
struct GermanTranslatorApp: App {
    @StateObject private var store = AppStore()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .tint(GTTheme.navy)
        }
        .onChange(of: scenePhase) { _, phase in
            store.persist()
            _ = phase
        }
    }
}
