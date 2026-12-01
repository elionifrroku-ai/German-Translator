import SwiftUI

#if canImport(AVKit)
import AVKit
#endif

struct PracticeView: View {
    @EnvironmentObject private var store: AppStore
    @Environment(\.scenePhase) private var scenePhase
    var lesson: Lesson

    @State private var answer = ""
    @State private var feedback: TutorFeedback?
    @State private var appleTranslation: String?
    @State private var timerRunning = true

    var body: some View {
        let session = store.session(for: lesson)
        let excerpts = store.visibleExcerpts(for: lesson, session: session)
        let excerpt = excerpts.indices.contains(session.excerptIndex) ? excerpts[session.excerptIndex] : excerpts.first

        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header(session: session, excerpt: excerpt)
                if let excerpt {
                    media(excerpt: excerpt)
                    dialogueCard(excerpt: excerpt, session: session)
                    translationCard(excerpt: excerpt, session: session)
                    if session.practiceStep == .comprehension || session.practiceStep == .tutor {
                        answerCard(excerpt: excerpt, session: session)
                    }
                    if let feedback {
                        feedbackCard(feedback)
                    }
                    controls(excerpt: excerpt, session: session)
                } else {
                    Text("Mësimi nuk ka fragmente.")
                }
            }
            .padding(20)
        }
        .background(GTTheme.cream.ignoresSafeArea())
        .navigationTitle(lesson.titleAlbanian)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { timerRunning = true }
        .onDisappear {
            timerRunning = false
            store.speaker.stop()
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            guard timerRunning else { return }
            store.tick(lesson: lesson, scene: scenePhase == .active ? .active : .background)
        }
        .background {
            if let excerpt {
                AppleTranslationView(german: excerpt.germanText) { appleTranslation = $0 }
            }
        }
    }

    @ViewBuilder
    private func header(session: SessionState, excerpt: Excerpt?) -> some View {
        GTCard {
            Text(L10n.todayLesson).font(.caption).foregroundStyle(.secondary)
            if let excerpt {
                HStack {
                    Text(excerpt.title).font(.title3.bold()).foregroundStyle(GTTheme.navy)
                    Spacer()
                    Text("\(session.excerptIndex + 1)/\(max(store.visibleExcerpts(for: lesson, session: session).count, 1))")
                        .font(.caption.monospacedDigit())
                }
                HStack {
                    Text("\(L10n.levelEstimate): \(excerpt.effectiveLevel.rawValue)")
                    if excerpt.levelIsEstimate {
                        Text("vlerësim").font(.caption2).padding(4).background(GTTheme.gold.opacity(0.25)).clipShape(Capsule())
                    }
                }
                Picker(L10n.adjustLevel, selection: levelBinding(excerpt)) {
                    ForEach(CEFRLevel.allCases) { level in
                        Text(level.rawValue).tag(level)
                    }
                }
                .pickerStyle(.segmented)
                if session.adaptation.hintsEnabled {
                    Label("Fragmentet u shkurtuan dhe ndihma shqip është e hapur.", systemImage: "lightbulb")
                        .font(.footnote)
                        .foregroundStyle(GTTheme.moss)
                }
            }
            timeRow(session)
        }
    }

    private func timeRow(_ session: SessionState) -> some View {
        HStack {
            metric(L10n.practice, session.activePracticeSeconds)
            metric(L10n.tabPlan, session.breakSeconds)
            metric(L10n.background, session.backgroundSeconds)
        }
        .font(.caption2)
    }

    private func metric(_ title: String, _ value: TimeInterval) -> some View {
        VStack {
            Text(title)
            Text(clock(value)).monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func media(excerpt: Excerpt) -> some View {
        if let file = lesson.localMediaFileName {
            #if canImport(AVKit)
            LocalMediaPlayer(url: store.importedMediaURL(named: file), start: excerpt.time?.start ?? 0)
            #endif
        } else if let link = lesson.videoLink, let url = VideoURLParser().playbackURL(for: link) {
            BrowserView(title: link.title, url: url)
                .frame(height: 220)
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private func dialogueCard(excerpt: Excerpt, session: SessionState) -> some View {
        GTCard {
            ForEach(excerpt.turns) { turn in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(turn.speaker).font(.caption.bold()).foregroundStyle(GTTheme.gold)
                        if let start = turn.time?.start {
                            Text(clock(start)).font(.caption2.monospacedDigit()).foregroundStyle(.secondary)
                        }
                    }
                    Text(turn.german).font(.title3)
                }
            }
            HStack {
                GTButton(title: L10n.listen, systemImage: "speaker.wave.2.fill") {
                    store.speaker.speakGerman(excerpt.germanText)
                    store.goTo(step: .listen, lesson: lesson)
                }
                if session.adaptation.replayOffered || true {
                    GTButton(title: L10n.replay, systemImage: "arrow.counterclockwise", kind: .secondary) {
                        store.speaker.speakGerman(excerpt.germanText)
                    }
                }
            }
        }
    }

    private func translationCard(excerpt: Excerpt, session: SessionState) -> some View {
        GTCard {
            if session.translationRevealed || session.adaptation.hintsEnabled {
                Text(appleTranslation ?? excerpt.albanianText)
                    .font(.body)
                Text("Përkthimi mbetet në pajisje.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("Përkthimi shqip është i fshehur. Dëgjo më parë, pastaj zbuloje.")
                    .foregroundStyle(.secondary)
            }
            GTButton(
                title: session.translationRevealed ? L10n.hideTranslation : L10n.revealTranslation,
                systemImage: "character.book.closed",
                kind: .quiet
            ) {
                Task { await store.revealTranslation(for: lesson, excerpt: excerpt) }
                if session.practiceStep == .listen {
                    store.goTo(step: .translation, lesson: lesson)
                }
            }
            if session.practiceStep == .listen || session.practiceStep == .translation {
                GTButton(title: "Pyetja e kuptimit", systemImage: "questionmark.circle") {
                    store.goTo(step: .comprehension, lesson: lesson)
                }
            }
        }
    }

    private func answerCard(excerpt: Excerpt, session: SessionState) -> some View {
        let prompt: String = {
            if session.practiceStep == .comprehension {
                return excerpt.question.promptGerman
            }
            let tutor = DeterministicTutor().nextTutorQuestion(from: excerpt, turnIndex: session.tutorTurnIndex, previousAnswer: answer)
            return tutor.germanQuestion
        }()
        return GTCard {
            Text(L10n.typedOnly).font(.caption).foregroundStyle(.secondary)
            Text(prompt).font(.headline)
            if session.adaptation.hintsEnabled {
                Text(excerpt.question.hintAlbanian).font(.footnote).foregroundStyle(GTTheme.moss)
            }
            TextField(L10n.answerInGerman, text: $answer, axis: .vertical)
                .lineLimit(3...6)
                .padding(10)
                .background(GTTheme.cream)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            GTButton(title: L10n.sendAnswer, systemImage: "paperplane.fill") {
                Task {
                    feedback = await store.submitAnswer(
                        lesson: lesson,
                        excerpt: excerpt,
                        prompt: prompt,
                        answer: answer,
                        asComprehension: session.practiceStep == .comprehension
                    )
                    answer = ""
                }
            }
        }
    }

    private func feedbackCard(_ feedback: TutorFeedback) -> some View {
        GTCard {
            Text(L10n.feedback).font(.headline)
            Text(label(for: feedback.verdict)).font(.subheadline.bold())
            Text(feedback.albanianExplanation)
            Text(L10n.example).font(.caption).foregroundStyle(.secondary)
            Text(feedback.germanExample).font(.title3)
        }
    }

    private func controls(excerpt: Excerpt, session: SessionState) -> some View {
        GTCard {
            if session.practiceStep == .complete || session.practiceStep == .tutor {
                GTButton(title: L10n.continueTalk, systemImage: "bubble.left.and.bubble.right") {
                    store.goTo(step: .tutor, lesson: lesson)
                }
                GTButton(title: L10n.nextExcerpt, systemImage: "forward.fill", kind: .secondary) {
                    feedback = nil
                    store.moveToNextExcerpt(lesson: lesson)
                }
            }
            Button(timerRunning ? L10n.pause : L10n.resume) {
                timerRunning.toggle()
                store.persist()
            }
        }
    }

    private func levelBinding(_ excerpt: Excerpt) -> Binding<CEFRLevel> {
        Binding(
            get: { excerpt.learnerOverrideLevel ?? excerpt.estimatedLevel },
            set: { store.setLevel($0, lesson: lesson, excerptID: excerpt.id) }
        )
    }

    private func label(for verdict: AnswerVerdict) -> String {
        switch verdict {
        case .correct: return "E saktë"
        case .almost: return "Gati"
        case .incorrect: return "Provo përsëri"
        }
    }

    private func clock(_ time: TimeInterval) -> String {
        let total = Int(time)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
