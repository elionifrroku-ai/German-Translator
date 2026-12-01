import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        GTScreen(title: L10n.appName) {
            Text("Mëso gjermanisht nga videot, me përkthim shqip dhe bisedë të shkurtër në pajisje.")
                .foregroundStyle(GTTheme.ink.opacity(0.8))

            GTCard {
                Label(L10n.bundledBadge, systemImage: "airplane")
                    .foregroundStyle(GTTheme.moss)
                    .font(.subheadline.weight(.semibold))
                Text(store.bundledLesson.titleAlbanian)
                    .font(.title2.bold())
                    .foregroundStyle(GTTheme.navy)
                Text(store.bundledLesson.title)
                    .font(.headline)
                    .foregroundStyle(GTTheme.gold)
                Text("Dialog origjinal te furra e bukës, me titra, ushtrime dhe tutor. Funksionon pa internet.")
                NavigationLink {
                    PracticeView(lesson: store.bundledLesson)
                } label: {
                    Label(continueTitle, systemImage: "play.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .tint(GTTheme.navy)
            }

            GTCard {
                Text(L10n.onDevice)
                Text(L10n.airplane)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(AppVersion.albanianLine())
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("\(L10n.versionLabel) dhe \(L10n.buildLabel)")
            }

            if let message = store.lastMessage {
                GTCard {
                    Text(message)
                        .font(.footnote)
                }
            }
        }
    }

    private var continueTitle: String {
        let session = store.session(for: store.bundledLesson)
        return session.excerptIndex > 0 || session.practiceStep != .listen ? L10n.continueLesson : L10n.startLesson
    }
}
