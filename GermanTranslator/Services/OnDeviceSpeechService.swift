import Foundation

#if canImport(Speech)
import Speech
import AVFoundation
#endif

enum SpeechServiceError: LocalizedError {
    case unavailable
    case failed(String)

    var errorDescription: String? {
        switch self {
        case .unavailable:
            return L10n.speechUnavailable
        case .failed(let message):
            return message
        }
    }
}

struct OnDeviceSpeechService: Sendable {
    func transcribeGerman(url: URL) async throws -> String {
        #if canImport(Speech)
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "de-DE")), recognizer.isAvailable else {
            throw SpeechServiceError.unavailable
        }
        let authorized = await requestSpeechAuthorization()
        guard authorized else { throw SpeechServiceError.unavailable }
        if #available(iOS 13.0, *) {
            let request = SFSpeechURLRecognitionRequest(url: url)
            request.requiresOnDeviceRecognition = true
            request.shouldReportPartialResults = false
            request.taskHint = .dictation
            return try await withCheckedThrowingContinuation { continuation in
                var finished = false
                recognizer.recognitionTask(with: request) { result, error in
                    if let error {
                        if !finished {
                            finished = true
                            continuation.resume(throwing: SpeechServiceError.failed(error.localizedDescription))
                        }
                        return
                    }
                    if let result, result.isFinal {
                        if !finished {
                            finished = true
                            continuation.resume(returning: result.bestTranscription.formattedString)
                        }
                    }
                }
            }
        }
        throw SpeechServiceError.unavailable
        #else
        throw SpeechServiceError.unavailable
        #endif
    }

    #if canImport(Speech)
    private func requestSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }
    #endif
}

struct SpeechPlaybackService {
    func speakGerman(_ text: String) {
        #if canImport(AVFoundation)
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "de-DE")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        Self.synthesizer.stopSpeaking(at: .immediate)
        Self.synthesizer.speak(utterance)
        #endif
    }

    func stop() {
        #if canImport(AVFoundation)
        Self.synthesizer.stopSpeaking(at: .immediate)
        #endif
    }

    #if canImport(AVFoundation)
    private static let synthesizer = AVSpeechSynthesizer()
    #endif
}
