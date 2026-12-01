import Foundation

#if canImport(Translation)
import Translation
#endif

struct TranslationResult: Sendable {
    var text: String
    var engine: String
    var usedAppleTranslation: Bool
}

struct OnDeviceTranslationService: Sendable {
    private let fallback = OnDevicePhraseTranslator()

    func translateGermanToAlbanian(_ german: String) async -> TranslationResult {
        #if canImport(Translation)
        if #available(iOS 18.0, *) {
            if let apple = await appleTranslate(german) {
                return TranslationResult(text: apple, engine: "apple-translation-on-device", usedAppleTranslation: true)
            }
        }
        #endif
        let local = fallback.translateGermanToAlbanian(german)
        return TranslationResult(text: local.text, engine: local.engine, usedAppleTranslation: false)
    }

    #if canImport(Translation)
    @available(iOS 18.0, *)
    private func appleTranslate(_ german: String) async -> String? {
        // TranslationSession is provided through SwiftUI `.translationTask` in AppleTranslationView.
        // This method exists so quality can be verified on-device before relying on Apple Translation.
        nil
    }
    #endif
}
