import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        TabView(selection: $store.selectedTab) {
            HomeView()
                .tabItem { Label(AppTab.home.title, systemImage: AppTab.home.symbol) }
                .tag(AppTab.home)
            DiscoverView()
                .tabItem { Label(AppTab.discover.title, systemImage: AppTab.discover.symbol) }
                .tag(AppTab.discover)
            LibraryView()
                .tabItem { Label(AppTab.library.title, systemImage: AppTab.library.symbol) }
                .tag(AppTab.library)
            PlanView()
                .tabItem { Label(AppTab.plan.title, systemImage: AppTab.plan.symbol) }
                .tag(AppTab.plan)
        }
    }
}

#Preview {
    RootView()
        .environmentObject(AppStore(directory: FileManager.default.temporaryDirectory.appendingPathComponent("gt-preview")))
}
