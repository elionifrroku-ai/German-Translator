import Foundation

#if canImport(FoundationModels)
import FoundationModels
#endif

struct OnDeviceTutorService: Sendable {
    private let deterministic = DeterministicTutor()

    func feedback(
        answer: String,
        expectedKeywords: [String],
        sampleAnswer: String,
        prompt: String,
        excerptGerman: String,
        albanianHint: String
    ) async -> TutorFeedback {
        let base = deterministic.feedback(
            answer: answer,
            expectedKeywords: expectedKeywords,
            sampleAnswer: sampleAnswer,
            prompt: prompt
        )
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            if let generated = await foundationFeedback(
                answer: answer,
                prompt: prompt,
                excerptGerman: excerptGerman,
                sampleAnswer: sampleAnswer,
                verdict: base.verdict
            ) {
                return generated
            }
        }
        #endif
        _ = albanianHint
        return base
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func foundationFeedback(
        answer: String,
        prompt: String,
        excerptGerman: String,
        sampleAnswer: String,
        verdict: AnswerVerdict
    ) async -> TutorFeedback? {
        do {
            let session = LanguageModelSession()
            let instruction = """
            Ti je tutor gjermanishtjeje për folës shqip. Punon vetëm në pajisje.
            Dialogu gjerman: \(excerptGerman)
            Pyetja: \(prompt)
            Përgjigjja e nxënësit: \(answer)
            Shembulli: \(sampleAnswer)
            Jep 1 fjali shqip me vërejtje konkrete dhe 1 fjali gjermane natyrale si shembull.
            Formati:
            SQ: ...
            DE: ...
            """
            let response = try await session.respond(to: instruction)
            let text = String(describing: response.content)
            let albanian = extractLine(text, prefix: "SQ:") ?? text
            let german = extractLine(text, prefix: "DE:") ?? sampleAnswer
            return TutorFeedback(verdict: verdict, albanianExplanation: albanian, germanExample: german, score: verdict == .correct ? 1 : 0.5)
        } catch {
            return nil
        }
    }

    private func extractLine(_ text: String, prefix: String) -> String? {
        text.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .first(where: { $0.hasPrefix(prefix) })
            .map { $0.replacingOccurrences(of: prefix, with: "").trimmingCharacters(in: .whitespaces) }
    }
    #endif
}
