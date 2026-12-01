import SwiftUI

enum GTTheme {
    static let navy = Color(red: 0.10, green: 0.18, blue: 0.32)
    static let gold = Color(red: 0.82, green: 0.62, blue: 0.23)
    static let cream = Color(red: 0.98, green: 0.96, blue: 0.91)
    static let card = Color.white.opacity(0.92)
    static let ink = Color(red: 0.13, green: 0.14, blue: 0.18)
    static let moss = Color(red: 0.18, green: 0.42, blue: 0.33)
}

struct GTScreen<Content: View>: View {
    var title: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    content()
                }
                .padding(20)
            }
            .background(GTTheme.cream.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

struct GTCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GTTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: GTTheme.navy.opacity(0.08), radius: 8, y: 3)
    }
}

struct GTButton: View {
    var title: String
    var systemImage: String
    var kind: Kind = .primary
    var action: () -> Void

    enum Kind { case primary, secondary, quiet }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
        }
        .buttonStyle(.borderedProminent)
        .tint(kind == .primary ? GTTheme.navy : kind == .secondary ? GTTheme.moss : GTTheme.gold)
    }
}
