import SwiftUI

/// The app's root: a bottom tab bar with Journey, Shop, Saved and Profile.
struct ContentView: View {
    enum Tab: Hashable { case journey, shop, saved, profile }

    @State private var tab: Tab = .journey

    var body: some View {
        TabView(selection: $tab) {
            JourneyView()
                .tabItem { Label("Journey", systemImage: "map.fill") }
                .tag(Tab.journey)

            ShopView()
                .tabItem { Label("Shop", systemImage: "bag.fill") }
                .tag(Tab.shop)

            SavedView()
                .tabItem { Label("Saved", systemImage: "bookmark.fill") }
                .tag(Tab.saved)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(Tab.profile)
        }
        .tint(brand)
    }
}

#Preview {
    ContentView()
        .environment(ProgressStore())
}
