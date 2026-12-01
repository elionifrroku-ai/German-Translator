import SwiftUI

#if canImport(WebKit)
import WebKit
#endif

struct BrowserView: View {
    var title: String
    var url: URL

    var body: some View {
        #if canImport(WebKit)
        WebKitView(url: url)
            .ignoresSafeArea(edges: .bottom)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        #else
        Text("Luajtja e videove kërkon iPhone.")
        #endif
    }
}

#if canImport(WebKit)
struct WebKitView: UIViewRepresentable {
    var url: URL

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.allowsBackForwardNavigationGestures = true
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
#endif

#if canImport(AVKit)
import AVKit
import CoreMedia
#endif

struct LocalMediaPlayer: View {
    var url: URL
    var start: TimeInterval
    #if canImport(AVKit)
    @State private var player: AVPlayer?
    #endif

    var body: some View {
        #if canImport(AVKit)
        Group {
            if let player {
                VideoPlayer(player: player)
            } else {
                Rectangle().fill(GTTheme.navy.opacity(0.08))
            }
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onAppear {
            let created = AVPlayer(url: url)
            if start > 0 {
                created.seek(to: CMTime(seconds: start, preferredTimescale: 600))
            }
            created.play()
            player = created
        }
        .onDisappear { player?.pause() }
        #else
        EmptyView()
        #endif
    }
}
