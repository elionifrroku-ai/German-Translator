import Foundation

public struct TranscriptSplitter: Sendable {
    public init() {}

    public func split(transcript: Transcript, targetTurns: Int = 2) -> [[CaptionCue]] {
        let cues = transcript.cues.filter { !$0.text.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !cues.isEmpty else { return [] }
        if cues.count <= targetTurns {
            return [cues]
        }

        var groups: [[CaptionCue]] = []
        var current: [CaptionCue] = []
        var lastSpeaker: String?
        for cue in cues {
            let speakerChanged = cue.speaker != nil && lastSpeaker != nil && cue.speaker != lastSpeaker
            let longEnough = current.count >= targetTurns
            let tooLong = current.count >= max(targetTurns + 1, 3)
            if tooLong || (longEnough && speakerChanged) {
                groups.append(current)
                current = [cue]
            } else {
                current.append(cue)
            }
            lastSpeaker = cue.speaker ?? lastSpeaker
        }
        if !current.isEmpty {
            if let last = groups.last, current.count == 1, last.count < 4 {
                groups[groups.count - 1] = last + current
            } else {
                groups.append(current)
            }
        }
        return groups
    }

    public func timeRange(for cues: [CaptionCue]) -> TimeRange? {
        guard let first = cues.first else { return nil }
        return TimeRange(start: first.time.start, end: cues.last?.time.end ?? first.time.end)
    }
}

public struct AnswerEvaluator: Sendable {
    public init() {}

    public func evaluate(answer: String, expectedKeywords: [String], sampleAnswer: String) -> (verdict: AnswerVerdict, score: Double) {
        let answerTokens = Set(CEFREstimator().tokenize(answer))
        let expected = expectedKeywords.flatMap { CEFREstimator().tokenize($0) }
        let sampleTokens = Set(CEFREstimator().tokenize(sampleAnswer))
        guard !answerTokens.isEmpty else { return (.incorrect, 0) }

        let expectedHits = expected.filter { answerTokens.contains($0) }.count
        let sampleHits = sampleTokens.intersection(answerTokens).count
        let expectedScore = expected.isEmpty ? 0 : Double(expectedHits) / Double(expected.count)
        let sampleScore = sampleTokens.isEmpty ? 0 : Double(sampleHits) / Double(sampleTokens.count)
        let score = max(expectedScore, sampleScore * 0.85 + expectedScore * 0.15)

        if score >= 0.72 { return (.correct, min(1, score)) }
        if score >= 0.4 { return (.almost, score) }
        return (.incorrect, score)
    }
}

public struct DeterministicTutor: Sendable {
    private let evaluator = AnswerEvaluator()
    private let translator = OnDevicePhraseTranslator()

    public init() {}

    public func feedback(
        answer: String,
        expectedKeywords: [String],
        sampleAnswer: String,
        prompt: String
    ) -> TutorFeedback {
        let result = evaluator.evaluate(answer: answer, expectedKeywords: expectedKeywords, sampleAnswer: sampleAnswer)
        let explanation: String
        switch result.verdict {
        case .correct:
            explanation = "Përgjigjja jote në gjermanisht është e qartë dhe i përmban fjalët kryesore. Vazhdo me të njëjtin ritëm."
        case .almost:
            explanation = "Je afër. Mbaj kuptimin, por shto fjalët që mungojnë dhe mbaj rendin e fjalisë gjermane."
        case .incorrect:
            explanation = "Përgjigjja nuk e mbulon ende idenë kryesore. Dëgjo përsëri fragmentin dhe përdor fjalët e dialogut, jo përkthimin shqip."
        }
        return TutorFeedback(
            verdict: result.verdict,
            albanianExplanation: explanation,
            germanExample: sampleAnswer,
            score: result.score
        )
    }

    public func nextTutorQuestion(from excerpt: Excerpt, turnIndex: Int, previousAnswer: String) -> TutorPrompt {
        if excerpt.tutorPrompts.indices.contains(turnIndex) {
            return excerpt.tutorPrompts[turnIndex]
        }
        let german = excerpt.germanText
        let fallbacks = [
            TutorPrompt(
                germanQuestion: "Kannst du den letzten Satz mit eigenen Worten wiederholen?",
                expectedKeywords: CEFREstimator().tokenize(german),
                sampleAnswerGerman: excerpt.turns.last?.german ?? german,
                topicAlbanian: "Përsëritje me fjalët e veta"
            ),
            TutorPrompt(
                germanQuestion: "Warum ist das in diesem Gespräch wichtig?",
                expectedKeywords: ["weil", "wichtig"] + CEFREstimator().tokenize(excerpt.topicAlbanianFallback),
                sampleAnswerGerman: "Das ist wichtig, weil wir die Situation im Alltag brauchen.",
                topicAlbanian: "Arsyeja e dialogut"
            ),
            TutorPrompt(
                germanQuestion: "Stelle jetzt selbst eine kurze Frage zu diesem Dialog.",
                expectedKeywords: ["wie", "was", "warum"],
                sampleAnswerGerman: "Was möchtest du kaufen?",
                topicAlbanian: "Pyetje e nxënësit"
            )
        ]
        return fallbacks[turnIndex % fallbacks.count]
    }
}

private extension Excerpt {
    var topicAlbanianFallback: String { title }
}

public struct LessonGenerator: Sendable {
    private let splitter = TranscriptSplitter()
    private let estimator = CEFREstimator()
    private let translator = OnDevicePhraseTranslator()

    public init() {}

    public func generateLesson(
        title: String,
        titleAlbanian: String? = nil,
        topic: String,
        transcript: Transcript,
        source: MediaKind,
        videoLink: SavedVideoLink? = nil,
        localMediaFileName: String? = nil,
        isBundled: Bool = false
    ) -> Lesson {
        let groups = splitter.split(transcript: transcript)
        let excerpts: [Excerpt] = groups.enumerated().map { index, cues in
            makeExcerpt(index: index, cues: cues, topic: topic)
        }
        return Lesson(
            title: title,
            titleAlbanian: titleAlbanian ?? translator.translateGermanToAlbanian(title).text,
            topic: topic,
            source: source,
            videoLink: videoLink,
            localMediaFileName: localMediaFileName,
            transcript: transcript,
            excerpts: excerpts.isEmpty ? [makeExcerpt(index: 0, cues: transcript.cues, topic: topic)] : excerpts,
            isBundled: isBundled
        )
    }

    public func makeExcerpt(index: Int, cues: [CaptionCue], topic: String) -> Excerpt {
        let time = TranscriptSplitter().timeRange(for: cues)
        let germanJoined = cues.map(\.text).joined(separator: " ")
        let estimate = estimator.estimate(text: germanJoined, time: time)
        let turns = cues.map { cue in
            DialogueTurn(
                speaker: cue.speaker ?? "Sprecher",
                german: cue.text,
                albanian: translator.translateGermanToAlbanian(cue.text).text,
                time: cue.time
            )
        }
        let question = makeQuestion(from: cues, topic: topic)
        let prompts = makeTutorPrompts(from: cues, topic: topic)
        return Excerpt(
            title: "Fragment \(index + 1)",
            turns: turns,
            time: time,
            estimatedLevel: estimate.level,
            question: question,
            tutorPrompts: prompts
        )
    }

    public func adaptedExcerpts(_ excerpts: [Excerpt], adaptation: AdaptationState) -> [Excerpt] {
        if adaptation.excerptLengthBias < 0 {
            return excerpts.flatMap { excerpt -> [Excerpt] in
                if excerpt.turns.count <= 1 { return [excerpt] }
                let midpoint = max(1, excerpt.turns.count / 2)
                let firstTurns = Array(excerpt.turns.prefix(midpoint))
                let secondTurns = Array(excerpt.turns.suffix(from: midpoint))
                return [
                    rebuilt(excerpt, turns: firstTurns, titleSuffix: "a"),
                    rebuilt(excerpt, turns: secondTurns, titleSuffix: "b")
                ]
            }
        }
        if adaptation.excerptLengthBias > 0, excerpts.count > 1 {
            var merged: [Excerpt] = []
            var index = 0
            while index < excerpts.count {
                if index + 1 < excerpts.count {
                    let left = excerpts[index]
                    let right = excerpts[index + 1]
                    merged.append(rebuilt(left, turns: left.turns + right.turns, titleSuffix: "+"))
                    index += 2
                } else {
                    merged.append(excerpts[index])
                    index += 1
                }
            }
            return merged
        }
        return excerpts
    }

    private func rebuilt(_ excerpt: Excerpt, turns: [DialogueTurn], titleSuffix: String) -> Excerpt {
        var copy = excerpt
        copy.id = excerpt.id + "-" + titleSuffix
        copy.title = excerpt.title + titleSuffix
        copy.turns = turns
        copy.time = TimeRange(start: turns.first?.time?.start ?? excerpt.time?.start ?? 0, end: turns.last?.time?.end)
        copy.estimatedLevel = CEFREstimator().estimate(text: turns.map(\.german).joined(separator: " "), time: copy.time).level
        return copy
    }

    private func makeQuestion(from cues: [CaptionCue], topic: String) -> ComprehensionQuestion {
        let first = cues.first?.text ?? topic
        let tokens = CEFREstimator().tokenize(first)
        let keywords = Array(tokens.prefix(4))
        let prompt: String
        if first.lowercased().contains("warum") || first.lowercased().contains("weil") {
            prompt = "Warum passiert das in diesem Gespräch?"
        } else if first.lowercased().contains("kaufen") || first.lowercased().contains("kosten") {
            prompt = "Was wird gekauft oder bezahlt?"
        } else {
            prompt = "Was wird hier gesagt?"
        }
        return ComprehensionQuestion(
            promptGerman: prompt,
            expectedKeywords: keywords.isEmpty ? ["ist"] : keywords,
            sampleAnswerGerman: first,
            hintAlbanian: translator.translateGermanToAlbanian(first).text
        )
    }

    private func makeTutorPrompts(from cues: [CaptionCue], topic: String) -> [TutorPrompt] {
        let text = cues.map(\.text).joined(separator: " ")
        let tokens = Array(CEFREstimator().tokenize(text).prefix(6))
        return [
            TutorPrompt(
                germanQuestion: "Wiederhole die wichtigste Information mit einem vollen Satz.",
                expectedKeywords: tokens,
                sampleAnswerGerman: cues.first?.text ?? text,
                topicAlbanian: "Përsëritja e informacionit kryesor"
            ),
            TutorPrompt(
                germanQuestion: "Antworte als zweite Person im Dialog.",
                expectedKeywords: tokens,
                sampleAnswerGerman: cues.last?.text ?? text,
                topicAlbanian: "Roli i personit të dytë"
            ),
            TutorPrompt(
                germanQuestion: "Stelle eine höfliche Frage zum Thema \(topic).",
                expectedKeywords: ["bitte", "wie", "was"] + CEFREstimator().tokenize(topic),
                sampleAnswerGerman: "Kannst du das bitte noch einmal sagen?",
                topicAlbanian: "Pyetje e sjellshme rreth temës"
            )
        ]
    }
}

public struct AdaptationEngine: Sendable {
    public init() {}

    public func record(verdict: AnswerVerdict, in state: AdaptationState) -> AdaptationState {
        var next = state
        switch verdict {
        case .correct:
            next.consecutiveSuccesses += 1
            next.consecutiveDifficulties = 0
        case .almost:
            next.consecutiveSuccesses = 0
            next.consecutiveDifficulties += 1
        case .incorrect:
            next.consecutiveSuccesses = 0
            next.consecutiveDifficulties += 1
        }

        if next.consecutiveDifficulties >= 2 {
            next.excerptLengthBias = min(-1, next.excerptLengthBias - 1)
            next.hintsEnabled = true
            next.replayOffered = true
            next.difficultyShift = max(-2, next.difficultyShift - 1)
            next.consecutiveDifficulties = 0
        }
        if next.consecutiveSuccesses >= 3 {
            next.excerptLengthBias = min(1, next.excerptLengthBias + 1)
            next.hintsEnabled = false
            next.replayOffered = false
            next.difficultyShift = min(2, next.difficultyShift + 1)
            next.consecutiveSuccesses = 0
        }
        return next
    }
}
