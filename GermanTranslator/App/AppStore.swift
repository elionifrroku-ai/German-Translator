import Foundation
import SwiftUI

@MainActor
final class AppStore: ObservableObject {
    @Published private(set) var library: AppLibrary
    @Published var selectedTab: AppTab = .home
    @Published var discoveryTopic = "Bäckerei"
    @Published var pastedLink = ""
    @Published var pastedTranscript = ""
    @Published var lastMessage: String?
    @Published var isTranscribing = false

    let speech = OnDeviceSpeechService()
    let translation = OnDeviceTranslationService()
    let tutor = OnDeviceTutorService()
    let speaker = SpeechPlaybackService()

    private let store: PersistenceStore
    private let generator = LessonGenerator()
    private let planEngine = DailyPlanEngine()
    private let parser = CaptionParser()
    private let videoParser = VideoURLParser()
    private let adaptationEngine = AdaptationEngine()
    private let clock = SessionClock()
    private let flow = PracticeFlow()

    init(directory: URL? = nil) {
        let dir = directory ?? Self.defaultDirectory()
        store = PersistenceStore(directory: dir)
        let bundled = BundledLessonFactory.make()
        let snapshot = (try? store.load()) ?? AppSnapshot()
        library = AppLibrary(snapshot: snapshot, bundledLesson: bundled)
        if library.snapshot.plans[planEngine.dateKey(Date())] == nil {
            library.save(plan: planEngine.makePlan())
            persist()
        }
    }

    var todayPlan: DailyPlan {
        let key = planEngine.dateKey(Date())
        return library.snapshot.plans[key] ?? planEngine.makePlan()
    }

    var bundledLesson: Lesson {
        library.snapshot.lessons.first(where: \.isBundled) ?? BundledLessonFactory.make()
    }

    func persist() {
        do {
            try store.save(library.snapshot)
        } catch {
            lastMessage = "Ruajtja në pajisje dështoi: \(error.localizedDescription)"
        }
    }

    func savePastedLink() {
        let raw = pastedLink.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let parsed = videoParser.parse(raw) else {
            lastMessage = "Lidhja duhet të fillojë me https://. Mund të ngjitësh YouTube, Google Videos, Vimeo ose platforma të tjera."
            return
        }
        let link = SavedVideoLink(
            title: discoveryTopic.isEmpty ? parsed.provider.rawValue : discoveryTopic,
            urlString: parsed.original,
            provider: parsed.provider,
            topic: discoveryTopic,
            startSeconds: parsed.startSeconds,
            hasAccessibleTranscript: false,
            notes: L10n.noTranscriptBody
        )
        library.save(link: link)
        persist()
        pastedLink = ""
        lastMessage = L10n.noTranscriptTitle
    }

    func createLessonFromTranscript(title: String, source: MediaKind) {
        do {
            let transcript = try parser.parse(text: pastedTranscript, source: source)
            let lesson = generator.generateLesson(
                title: title.isEmpty ? "Mësim i importuar" : title,
                topic: discoveryTopic,
                transcript: transcript,
                source: source
            )
            library.upsert(lesson: lesson)
            persist()
            pastedTranscript = ""
            lastMessage = "Mësimi u krijua në pajisje. Nuk u dërgua asnjë tekst në re."
        } catch {
            lastMessage = "Transkripti është bosh. Ngjit tekst gjerman ose importo SRT/VTT."
        }
    }

    func importCaptionFile(name: String, text: String) {
        do {
            let transcript = try parser.parseFile(named: name, contents: text)
            let lesson = generator.generateLesson(
                title: name,
                topic: discoveryTopic,
                transcript: transcript,
                source: .captions
            )
            library.upsert(lesson: lesson)
            persist()
            lastMessage = "Titrat u analizuan në iPhone."
        } catch {
            lastMessage = "Skedari i titrave nuk u lexua. Provo SRT, VTT ose tekst të thjeshtë."
        }
    }

    func importMedia(name: String, data: Data, transcribe: Bool) async {
        do {
            let url = try store.saveImportedFile(named: name, data: data)
            if name.lowercased().hasSuffix(".srt") || name.lowercased().hasSuffix(".vtt") || name.lowercased().hasSuffix(".txt") {
                let text = String(data: data, encoding: .utf8) ?? String(decoding: data, as: UTF8.self)
                importCaptionFile(name: name, text: text)
                return
            }
            guard transcribe else {
                lastMessage = "Media u ruajt lokalisht. Shto titra ose transkript për ushtrimet."
                return
            }
            isTranscribing = true
            defer { isTranscribing = false }
            let german = try await speech.transcribeGerman(url: url)
            let transcript = try parser.parse(text: german, source: name.lowercased().contains("mp3") || name.lowercased().contains("m4a") || name.lowercased().contains("wav") ? .importedAudio : .importedVideo)
            let lesson = generator.generateLesson(
                title: name,
                topic: discoveryTopic,
                transcript: transcript,
                source: transcript.source,
                localMediaFileName: name
            )
            library.upsert(lesson: lesson)
            persist()
            lastMessage = "Transkriptimi gjerman u bë në pajisje."
        } catch {
            lastMessage = error.localizedDescription
        }
    }

    func session(for lesson: Lesson) -> SessionState {
        library.session(for: lesson.id) ?? SessionState(lessonId: lesson.id)
    }

    func visibleExcerpts(for lesson: Lesson, session: SessionState) -> [Excerpt] {
        generator.adaptedExcerpts(lesson.excerpts, adaptation: session.adaptation)
    }

    func updateSession(_ session: SessionState) {
        var next = session
        next.lastUpdated = Date()
        library.save(session: next)
        persist()
    }

    func submitAnswer(lesson: Lesson, excerpt: Excerpt, prompt: String, answer: String, asComprehension: Bool) async -> TutorFeedback {
        let translatedHint = await translation.translateGermanToAlbanian(excerpt.germanText)
        let sample = asComprehension ? excerpt.question.sampleAnswerGerman : (excerpt.tutorPrompts.first?.sampleAnswerGerman ?? excerpt.question.sampleAnswerGerman)
        let keywords = asComprehension ? excerpt.question.expectedKeywords : (excerpt.tutorPrompts.first?.expectedKeywords ?? excerpt.question.expectedKeywords)
        let feedback = await tutor.feedback(
            answer: answer,
            expectedKeywords: keywords,
            sampleAnswer: sample,
            prompt: prompt,
            excerptGerman: excerpt.germanText,
            albanianHint: translatedHint.text
        )
        var session = self.session(for: lesson)
        session.answers.append(LearnerUtterance(excerptId: excerpt.id, prompt: prompt, typedAnswer: answer, feedback: feedback))
        session.adaptation = adaptationEngine.record(verdict: feedback.verdict, in: session.adaptation)
        if feedback.verdict != .correct {
            library.recordMissed(german: excerpt.turns.first?.german ?? excerpt.germanText, albanian: excerpt.turns.first?.albanian ?? translatedHint.text)
        }
        if asComprehension {
            session.practiceStep = .tutor
            session.tutorTurnIndex = 0
        } else {
            let maxTurns = flow.tutorTurnCount(for: excerpt)
            if session.tutorTurnIndex + 1 >= maxTurns {
                session.practiceStep = .complete
            } else {
                session.tutorTurnIndex += 1
            }
        }
        updateSession(session)
        return feedback
    }

    func goTo(step: PracticeStep, lesson: Lesson) {
        var session = self.session(for: lesson)
        session.practiceStep = step
        if step == .listen { session.translationRevealed = false }
        updateSession(session)
    }

    func revealTranslation(for lesson: Lesson, excerpt: Excerpt) async {
        var session = self.session(for: lesson)
        session.translationRevealed = true
        if excerpt.turns.contains(where: { $0.albanian == $0.german || $0.albanian.isEmpty }) {
            let translated = await translation.translateGermanToAlbanian(excerpt.germanText)
            lastMessage = translated.usedAppleTranslation ? nil : L10n.translationFallback
        }
        updateSession(session)
    }

    func moveToNextExcerpt(lesson: Lesson) {
        var session = self.session(for: lesson)
        let excerpts = visibleExcerpts(for: lesson, session: session)
        if session.excerptIndex + 1 < excerpts.count {
            session.excerptIndex += 1
            session.practiceStep = .listen
            session.tutorTurnIndex = 0
            session.translationRevealed = false
        } else {
            session.practiceStep = .complete
        }
        updateSession(session)
    }

    func tick(lesson: Lesson, scene: SessionScene) {
        var session = self.session(for: lesson)
        let kind = todayPlan.currentBlock?.kind ?? .practice
        session = clock.tick(state: session, seconds: 1, scene: scene, planKind: kind)
        library.save(session: session)
        library.save(plan: planEngine.advance(plan: todayPlan, seconds: scene == .background ? 0 : 1, kind: kind))
        let elapsed = session.activePracticeSeconds + session.breakSeconds + session.backgroundSeconds
        if Int(elapsed) % 5 == 0 {
            persist()
        }
    }

    func setLevel(_ level: CEFRLevel, lesson: Lesson, excerptID: String) {
        guard var current = library.snapshot.lessons.first(where: { $0.id == lesson.id }) else { return }
        if let index = current.excerpts.firstIndex(where: { $0.id == excerptID }) {
            current.excerpts[index].learnerOverrideLevel = level
            library.upsert(lesson: current)
            persist()
        }
    }

    func importedMediaURL(named name: String) -> URL {
        store.importedFileURL(named: name)
    }

    private static func defaultDirectory() -> URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base.appendingPathComponent("GermanTranslator", isDirectory: true)
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case home, discover, library, plan
    var id: String { rawValue }
    var title: String {
        switch self {
        case .home: return L10n.tabHome
        case .discover: return L10n.tabDiscover
        case .library: return L10n.tabLibrary
        case .plan: return L10n.tabPlan
        }
    }
    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .discover: return "play.rectangle.fill"
        case .library: return "books.vertical.fill"
        case .plan: return "calendar"
        }
    }
}
