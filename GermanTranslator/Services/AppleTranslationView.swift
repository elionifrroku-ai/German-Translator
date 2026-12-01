import SwiftUI

#if canImport(Translation)
import Translation
#endif

struct AppleTranslationView: View {
    var german: String
    var onTranslated: (String) -> Void

    var body: some View {
        #if canImport(Translation)
        if #available(iOS 18.0, *) {
            TranslationTrigger(german: german, onTranslated: onTranslated)
                .frame(width: 0, height: 0)
        } else {
            EmptyView()
        }
        #else
        EmptyView()
        #endif
    }
}

#if canImport(Translation)
@available(iOS 18.0, *)
private struct TranslationTrigger: View {
    var german: String
    var onTranslated: (String) -> Void
    @State private var configuration: TranslationSession.Configuration?

    var body: some View {
        Color.clear
            .translationTask(configuration) { session in
                do {
                    let response = try await session.translate(german)
                    await MainActor.run {
                        onTranslated(response.targetText)
                    }
                } catch {
                    // Apple Translation for de→sq may be unavailable. Lexicon fallback remains.
                }
            }
            .onAppear {
                configuration = TranslationSession.Configuration(
                    source: Locale.Language(identifier: "de"),
                    target: Locale.Language(identifier: "sq")
                )
            }
    }
}
#endif
