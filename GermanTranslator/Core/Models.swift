import Foundation

public enum CEFRLevel: String, Codable, CaseIterable, Identifiable, Sendable, Comparable {
    case a1 = "A1"
    case a2 = "A2"
    case b1 = "B1"
    case b2 = "B2"
    case c1 = "C1"
    case c2 = "C2"

    public var id: String { rawValue }

    public var displayName: String { rawValue }

    private var rank: Int {
        switch self {
        case .a1: return 0
        case .a2: return 1
        case .b1: return 2
        case .b2: return 3
        case .c1: return 4
        case .c2: return 5
        }
    }

    public static func < (lhs: CEFRLevel, rhs: CEFRLevel) -> Bool {
        lhs.rank < rhs.rank
    }

    public func shifting(by delta: Int) -> CEFRLevel {
        let levels = CEFRLevel.allCases
        let index = max(0, min(levels.count - 1, rank + delta))
        return levels[index]
    }
}

public enum MediaKind: String, Codable, Sendable {
    case remoteVideo
    case importedVideo
    case importedAudio
    case captions
    case pastedTranscript
    case bundled
}

public enum VideoProvider: String, Codable, Sendable {
    case youtube
    case googleVideos
    case vimeo
    case other
    case local
    case bundled
}

public struct TimeRange: Codable, Hashable, Sendable {
    public var start: TimeInterval
    public var end: TimeInterval?

    public init(start: TimeInterval, end: TimeInterval? = nil) {
        self.start = start
        self.end = end
    }

    public var duration: TimeInterval? {
        guard let end else { return nil }
        return max(0, end - start)
    }
}

public struct CaptionCue: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var time: TimeRange
    public var text: String
    public var speaker: String?

    public init(id: String = UUID().uuidString, time: TimeRange, text: String, speaker: String? = nil) {
        self.id = id
        self.time = time
        self.text = text
        self.speaker = speaker
    }
}

public struct Transcript: Codable, Hashable, Sendable {
    public var languageCode: String
    public var cues: [CaptionCue]
    public var plainText: String
    public var source: MediaKind

    public init(languageCode: String = "de", cues: [CaptionCue], plainText: String? = nil, source: MediaKind) {
        self.languageCode = languageCode
        self.cues = cues
        self.plainText = plainText ?? cues.map(\.text).joined(separator: " ")
        self.source = source
    }
}

public struct DialogueTurn: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var speaker: String
    public var german: String
    public var albanian: String
    public var time: TimeRange?

    public init(
        id: String = UUID().uuidString,
        speaker: String,
        german: String,
        albanian: String,
        time: TimeRange? = nil
    ) {
        self.id = id
        self.speaker = speaker
        self.german = german
        self.albanian = albanian
        self.time = time
    }
}

public struct ComprehensionQuestion: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var promptGerman: String
    public var expectedKeywords: [String]
    public var sampleAnswerGerman: String
    public var hintAlbanian: String

    public init(
        id: String = UUID().uuidString,
        promptGerman: String,
        expectedKeywords: [String],
        sampleAnswerGerman: String,
        hintAlbanian: String
    ) {
        self.id = id
        self.promptGerman = promptGerman
        self.expectedKeywords = expectedKeywords
        self.sampleAnswerGerman = sampleAnswerGerman
        self.hintAlbanian = hintAlbanian
    }
}

public struct TutorPrompt: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var germanQuestion: String
    public var expectedKeywords: [String]
    public var sampleAnswerGerman: String
    public var topicAlbanian: String

    public init(
        id: String = UUID().uuidString,
        germanQuestion: String,
        expectedKeywords: [String],
        sampleAnswerGerman: String,
        topicAlbanian: String
    ) {
        self.id = id
        self.germanQuestion = germanQuestion
        self.expectedKeywords = expectedKeywords
        self.sampleAnswerGerman = sampleAnswerGerman
        self.topicAlbanian = topicAlbanian
    }
}

public struct Excerpt: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var turns: [DialogueTurn]
    public var time: TimeRange?
    public var estimatedLevel: CEFRLevel
    public var learnerOverrideLevel: CEFRLevel?
    public var levelIsEstimate: Bool
    public var question: ComprehensionQuestion
    public var tutorPrompts: [TutorPrompt]
    public var missedPhraseReview: [String]

    public init(
        id: String = UUID().uuidString,
        title: String,
        turns: [DialogueTurn],
        time: TimeRange? = nil,
        estimatedLevel: CEFRLevel,
        learnerOverrideLevel: CEFRLevel? = nil,
        levelIsEstimate: Bool = true,
        question: ComprehensionQuestion,
        tutorPrompts: [TutorPrompt],
        missedPhraseReview: [String] = []
    ) {
        self.id = id
        self.title = title
        self.turns = turns
        self.time = time
        self.estimatedLevel = estimatedLevel
        self.learnerOverrideLevel = learnerOverrideLevel
        self.levelIsEstimate = levelIsEstimate
        self.question = question
        self.tutorPrompts = tutorPrompts
        self.missedPhraseReview = missedPhraseReview
    }

    public var effectiveLevel: CEFRLevel {
        learnerOverrideLevel ?? estimatedLevel
    }

    public var germanText: String {
        turns.map(\.german).joined(separator: " ")
    }

    public var albanianText: String {
        turns.map { "\($0.speaker): \($0.albanian)" }.joined(separator: "\n")
    }
}

public struct SavedVideoLink: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var urlString: String
    public var provider: VideoProvider
    public var topic: String
    public var startSeconds: TimeInterval
    public var createdAt: Date
    public var hasAccessibleTranscript: Bool
    public var notes: String

    public init(
        id: String = UUID().uuidString,
        title: String,
        urlString: String,
        provider: VideoProvider,
        topic: String,
        startSeconds: TimeInterval = 0,
        createdAt: Date = Date(),
        hasAccessibleTranscript: Bool = false,
        notes: String = ""
    ) {
        self.id = id
        self.title = title
        self.urlString = urlString
        self.provider = provider
        self.topic = topic
        self.startSeconds = startSeconds
        self.createdAt = createdAt
        self.hasAccessibleTranscript = hasAccessibleTranscript
        self.notes = notes
    }
}

public struct Lesson: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var title: String
    public var titleAlbanian: String
    public var topic: String
    public var source: MediaKind
    public var videoLink: SavedVideoLink?
    public var localMediaFileName: String?
    public var transcript: Transcript
    public var excerpts: [Excerpt]
    public var createdAt: Date
    public var isBundled: Bool

    public init(
        id: String = UUID().uuidString,
        title: String,
        titleAlbanian: String,
        topic: String,
        source: MediaKind,
        videoLink: SavedVideoLink? = nil,
        localMediaFileName: String? = nil,
        transcript: Transcript,
        excerpts: [Excerpt],
        createdAt: Date = Date(),
        isBundled: Bool = false
    ) {
        self.id = id
        self.title = title
        self.titleAlbanian = titleAlbanian
        self.topic = topic
        self.source = source
        self.videoLink = videoLink
        self.localMediaFileName = localMediaFileName
        self.transcript = transcript
        self.excerpts = excerpts
        self.createdAt = createdAt
        self.isBundled = isBundled
    }
}

public enum AnswerVerdict: String, Codable, Sendable {
    case correct
    case almost
    case incorrect
}

public struct TutorFeedback: Codable, Hashable, Sendable {
    public var verdict: AnswerVerdict
    public var albanianExplanation: String
    public var germanExample: String
    public var score: Double

    public init(verdict: AnswerVerdict, albanianExplanation: String, germanExample: String, score: Double) {
        self.verdict = verdict
        self.albanianExplanation = albanianExplanation
        self.germanExample = germanExample
        self.score = score
    }
}

public struct LearnerUtterance: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var excerptId: String
    public var prompt: String
    public var typedAnswer: String
    public var feedback: TutorFeedback
    public var createdAt: Date

    public init(
        id: String = UUID().uuidString,
        excerptId: String,
        prompt: String,
        typedAnswer: String,
        feedback: TutorFeedback,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.excerptId = excerptId
        self.prompt = prompt
        self.typedAnswer = typedAnswer
        self.feedback = feedback
        self.createdAt = createdAt
    }
}

public enum PlanBlockKind: String, Codable, Sendable {
    case practice
    case breakTime
    case review
}

public struct PlanBlock: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var kind: PlanBlockKind
    public var duration: TimeInterval
    public var elapsed: TimeInterval
    public var listeningShare: Double
    public var activeShare: Double

    public init(
        id: String = UUID().uuidString,
        kind: PlanBlockKind,
        duration: TimeInterval,
        elapsed: TimeInterval = 0,
        listeningShare: Double = 0.6,
        activeShare: Double = 0.4
    ) {
        self.id = id
        self.kind = kind
        self.duration = duration
        self.elapsed = elapsed
        self.listeningShare = listeningShare
        self.activeShare = activeShare
    }

    public var remaining: TimeInterval { max(0, duration - elapsed) }
    public var isComplete: Bool { elapsed >= duration }
}

public struct DailyPlan: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var dateKey: String
    public var blocks: [PlanBlock]
    public var currentBlockIndex: Int

    public init(id: String = UUID().uuidString, dateKey: String, blocks: [PlanBlock], currentBlockIndex: Int = 0) {
        self.id = id
        self.dateKey = dateKey
        self.blocks = blocks
        self.currentBlockIndex = currentBlockIndex
    }

    public var currentBlock: PlanBlock? {
        guard blocks.indices.contains(currentBlockIndex) else { return nil }
        return blocks[currentBlockIndex]
    }
}

public struct MissedPhrase: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var german: String
    public var albanian: String
    public var timesMissed: Int
    public var lastMissedAt: Date

    public init(
        id: String = UUID().uuidString,
        german: String,
        albanian: String,
        timesMissed: Int = 1,
        lastMissedAt: Date = Date()
    ) {
        self.id = id
        self.german = german
        self.albanian = albanian
        self.timesMissed = timesMissed
        self.lastMissedAt = lastMissedAt
    }
}

public struct AdaptationState: Codable, Hashable, Sendable {
    public var consecutiveSuccesses: Int
    public var consecutiveDifficulties: Int
    public var excerptLengthBias: Int
    public var hintsEnabled: Bool
    public var replayOffered: Bool
    public var difficultyShift: Int

    public init(
        consecutiveSuccesses: Int = 0,
        consecutiveDifficulties: Int = 0,
        excerptLengthBias: Int = 0,
        hintsEnabled: Bool = false,
        replayOffered: Bool = false,
        difficultyShift: Int = 0
    ) {
        self.consecutiveSuccesses = consecutiveSuccesses
        self.consecutiveDifficulties = consecutiveDifficulties
        self.excerptLengthBias = excerptLengthBias
        self.hintsEnabled = hintsEnabled
        self.replayOffered = replayOffered
        self.difficultyShift = difficultyShift
    }
}

public struct SessionState: Codable, Hashable, Sendable {
    public var lessonId: String
    public var excerptIndex: Int
    public var practiceStep: PracticeStep
    public var tutorTurnIndex: Int
    public var translationRevealed: Bool
    public var activePracticeSeconds: TimeInterval
    public var breakSeconds: TimeInterval
    public var backgroundSeconds: TimeInterval
    public var listeningSeconds: TimeInterval
    public var activeResponseSeconds: TimeInterval
    public var answers: [LearnerUtterance]
    public var adaptation: AdaptationState
    public var lastUpdated: Date

    public init(
        lessonId: String,
        excerptIndex: Int = 0,
        practiceStep: PracticeStep = .listen,
        tutorTurnIndex: Int = 0,
        translationRevealed: Bool = false,
        activePracticeSeconds: TimeInterval = 0,
        breakSeconds: TimeInterval = 0,
        backgroundSeconds: TimeInterval = 0,
        listeningSeconds: TimeInterval = 0,
        activeResponseSeconds: TimeInterval = 0,
        answers: [LearnerUtterance] = [],
        adaptation: AdaptationState = AdaptationState(),
        lastUpdated: Date = Date()
    ) {
        self.lessonId = lessonId
        self.excerptIndex = excerptIndex
        self.practiceStep = practiceStep
        self.tutorTurnIndex = tutorTurnIndex
        self.translationRevealed = translationRevealed
        self.activePracticeSeconds = activePracticeSeconds
        self.breakSeconds = breakSeconds
        self.backgroundSeconds = backgroundSeconds
        self.listeningSeconds = listeningSeconds
        self.activeResponseSeconds = activeResponseSeconds
        self.answers = answers
        self.adaptation = adaptation
        self.lastUpdated = lastUpdated
    }
}

public enum PracticeStep: String, Codable, Sendable {
    case listen
    case translation
    case comprehension
    case tutor
    case complete
}

public struct AppSnapshot: Codable, Sendable {
    public var lessons: [Lesson]
    public var links: [SavedVideoLink]
    public var sessions: [String: SessionState]
    public var plans: [String: DailyPlan]
    public var missedPhrases: [MissedPhrase]
    public var preferredLevel: CEFRLevel?

    public init(
        lessons: [Lesson] = [],
        links: [SavedVideoLink] = [],
        sessions: [String: SessionState] = [:],
        plans: [String: DailyPlan] = [:],
        missedPhrases: [MissedPhrase] = [],
        preferredLevel: CEFRLevel? = nil
    ) {
        self.lessons = lessons
        self.links = links
        self.sessions = sessions
        self.plans = plans
        self.missedPhrases = missedPhrases
        self.preferredLevel = preferredLevel
    }
}
