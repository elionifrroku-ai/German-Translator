import SwiftUI

struct DiscoverView: View {
    @EnvironmentObject private var store: AppStore
    @State private var browserURL: IdentifiedURL?

    var body: some View {
        GTScreen(title: L10n.discoverTitle) {
            GTCard {
                TextField(L10n.topicPlaceholder, text: $store.discoveryTopic)
                    .textInputAutocapitalization(.sentences)
                    .padding(10)
                    .background(GTTheme.cream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                let query = VideoDiscoveryQuery(topic: store.discoveryTopic)
                if let youtube = URL(string: query.youtubeURL) {
                    GTButton(title: L10n.searchYouTube, systemImage: "play.rectangle.fill") {
                        browserURL = IdentifiedURL(url: youtube, title: "YouTube")
                    }
                }
                if let google = URL(string: query.googleVideosURL) {
                    GTButton(title: L10n.searchGoogle, systemImage: "magnifyingglass", kind: .secondary) {
                        browserURL = IdentifiedURL(url: google, title: "Google Videos")
                    }
                }
                Text("Kërkimi hap ofruesin origjinal. Duhet internet. Lidhjet ruhen vetëm në këtë iPhone.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            GTCard {
                Text(L10n.pasteLink).font(.headline)
                TextField("https://", text: $store.pastedLink)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.URL)
                    .padding(10)
                    .background(GTTheme.cream)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                GTButton(title: L10n.saveLink, systemImage: "square.and.arrow.down", kind: .secondary) {
                    store.savePastedLink()
                }
            }

            GTCard {
                Text(L10n.savedLinks).font(.headline)
                if store.library.snapshot.links.isEmpty {
                    Text("Nuk ka ende lidhje të ruajtura.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.library.snapshot.links) { link in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(link.title).font(.headline)
                            Text(link.urlString).font(.caption).foregroundStyle(.secondary)
                            Text(L10n.noTranscriptTitle).font(.caption.weight(.semibold))
                            Text(L10n.noTranscriptBody).font(.caption)
                            if let url = URL(string: link.urlString) {
                                Button(L10n.replay) {
                                    let parser = VideoURLParser()
                                    let play = parser.playbackURL(for: link) ?? url
                                    browserURL = IdentifiedURL(url: play, title: link.title)
                                }
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
        }
        .sheet(item: $browserURL) { item in
            NavigationStack {
                BrowserView(title: item.title, url: item.url)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Mbyll") { browserURL = nil }
                        }
                    }
            }
        }
    }
}

struct IdentifiedURL: Identifiable {
    var id: String { url.absoluteString + title }
    var url: URL
    var title: String
}
