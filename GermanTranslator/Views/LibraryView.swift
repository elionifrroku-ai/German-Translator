import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject private var store: AppStore
    @State private var importing = false
    @State private var importTitle = "Mësim i ri"

    var body: some View {
        GTScreen(title: L10n.tabLibrary) {
            GTCard {
                TextField("Titulli i mësimit", text: $importTitle)
                    .padding(10)
                    .background(GTTheme.cream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                TextEditor(text: $store.pastedTranscript)
                    .frame(minHeight: 120)
                    .padding(8)
                    .background(GTTheme.cream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(alignment: .topLeading) {
                        if store.pastedTranscript.isEmpty {
                            Text(L10n.pasteTranscript)
                                .foregroundStyle(.secondary)
                                .padding(16)
                        }
                    }
                GTButton(title: L10n.createLesson, systemImage: "text.badge.plus") {
                    store.createLessonFromTranscript(title: importTitle, source: .pastedTranscript)
                }
                GTButton(title: "Importo video, audio ose SRT/VTT", systemImage: "square.and.arrow.down", kind: .secondary) {
                    importing = true
                }
                if store.isTranscribing {
                    ProgressView("Transkriptimi gjerman në pajisje…")
                }
            }

            ForEach(store.library.snapshot.lessons) { lesson in
                GTCard {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(lesson.titleAlbanian).font(.headline)
                            Text(lesson.title).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if lesson.isBundled {
                            Text("OFFLINE").font(.caption2.bold()).padding(6).background(GTTheme.gold.opacity(0.2)).clipShape(Capsule())
                        }
                    }
                    Text("\(lesson.excerpts.count) fragmente · \(lesson.source.rawValue)")
                        .font(.caption)
                    NavigationLink {
                        PracticeView(lesson: lesson)
                    } label: {
                        Label(L10n.continueLesson, systemImage: "play.fill")
                    }
                }
            }
        }
        .fileImporter(
            isPresented: $importing,
            allowedContentTypes: [.movie, .audio, .plainText, .data, UTType(filenameExtension: "srt") ?? .plainText, UTType(filenameExtension: "vtt") ?? .plainText],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let error):
            store.lastMessage = error.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessed = url.startAccessingSecurityScopedResource()
            defer { if accessed { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                let name = url.lastPathComponent
                Task { await store.importMedia(name: name, data: data, transcribe: true) }
            } catch {
                store.lastMessage = error.localizedDescription
            }
        }
    }
}
