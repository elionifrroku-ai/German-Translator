import SwiftUI

struct PlanView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        let plan = store.todayPlan
        let session = store.session(for: store.bundledLesson)
        GTScreen(title: L10n.tabPlan) {
            GTCard {
                Text(L10n.planIntro)
                Text(L10n.saveProgress).font(.footnote).foregroundStyle(.secondary)
            }

            ForEach(Array(plan.blocks.enumerated()), id: \.element.id) { index, block in
                GTCard {
                    HStack {
                        Text(title(for: block.kind)).font(.headline)
                        Spacer()
                        if index == plan.currentBlockIndex {
                            Text("tani").font(.caption.bold()).padding(6).background(GTTheme.gold.opacity(0.25)).clipShape(Capsule())
                        }
                    }
                    ProgressView(value: block.duration == 0 ? 0 : min(1, block.elapsed / block.duration))
                    Text("\(clock(block.elapsed)) / \(clock(block.duration))")
                        .font(.caption.monospacedDigit())
                    if block.kind == .practice {
                        Text("\(Int(block.listeningShare * 100))% \(L10n.listening) · \(Int(block.activeShare * 100))% \(L10n.active)")
                            .font(.caption)
                    }
                }
            }

            GTCard {
                Text(L10n.reviewTitle).font(.headline)
                if store.library.snapshot.missedPhrases.isEmpty {
                    Text("Nuk ka ende fjali të humbura. Ato shfaqen këtu pas përgjigjeve të vështira.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.library.snapshot.missedPhrases) { phrase in
                        VStack(alignment: .leading) {
                            Text(phrase.german).font(.headline)
                            Text(phrase.albanian).foregroundStyle(.secondary)
                            Text("\(phrase.timesMissed)×").font(.caption2)
                        }
                    }
                }
            }

            GTCard {
                Text("Kohët e seancës").font(.headline)
                Text("\(L10n.practice): \(clock(session.activePracticeSeconds))")
                Text("Pushime: \(clock(session.breakSeconds))")
                Text("\(L10n.background): \(clock(session.backgroundSeconds))")
                Text("\(L10n.listening): \(clock(session.listeningSeconds)) · \(L10n.active): \(clock(session.activeResponseSeconds))")
                    .font(.caption)
            }

            GTCard {
                Text(L10n.settingsTitle).font(.headline)
                Text(AppVersion.albanianLine())
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("\(L10n.versionLabel) dhe \(L10n.buildLabel)")
                Text(L10n.aboutHardware)
                    .font(.footnote)
            }
        }
    }

    private func title(for kind: PlanBlockKind) -> String {
        switch kind {
        case .practice: return "Bllok 12 min — \(L10n.practice)"
        case .breakTime: return L10n.breakTitle
        case .review: return L10n.reviewTitle
        }
    }

    private func clock(_ time: TimeInterval) -> String {
        let total = Int(time)
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
