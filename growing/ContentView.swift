import SwiftUI

enum AppTab: Hashable { case journey, shop, reviews, profile }

/// Shared navigation state, so one tab can send the user to another
/// (e.g. a milestone's "Wear" button opens its clothes in the Shop tab).
/// A page in the Shop tab: one milestone's Play or Wear products.
struct ShopRoute: Hashable {
    let milestone: Milestone
    let edit: ShopEdit
}

/// A page in the Shop tab: every product of one category (e.g. "Swaddles").
struct ShopCategoryRoute: Hashable {
    let milestone: Milestone
    let group: ProductGroup
}

@Observable final class AppRouter {
    var tab: AppTab = .journey
    /// The milestone card being shown. Presented from the root, above the TabView:
    /// a sheet attached inside a tab was re-presented by SwiftUI on returning to that tab.
    var card: Milestone?
    /// The Shop tab's navigation stack: ShopRoute, then optionally ShopCategoryRoute.
    var shopPath = NavigationPath()
    /// The product whose reviews the Reviews tab is showing.
    var reviewsQuery: ProductQuery?

    /// Switches to the Shop tab showing this milestone's Play or Wear products.
    func openShop(for milestone: Milestone, edit: ShopEdit) {
        card = nil
        shopPath = NavigationPath([ShopRoute(milestone: milestone, edit: edit)])
        tab = .shop
    }

    /// Switches to the Reviews tab showing reviews for this product.
    func openReviews(for query: ProductQuery) {
        reviewsQuery = query
        tab = .reviews
    }
}

/// The app's root: a bottom tab bar with Journey, Shop, Reviews and Profile.
struct ContentView: View {
    @State private var router = AppRouter()

    var body: some View {
        TabView(selection: $router.tab) {
            JourneyView()
                .tabItem { Label("Journey", systemImage: "map.fill") }
                .tag(AppTab.journey)

            ShopView()
                .tabItem { Label("Shop", systemImage: "bag.fill") }
                .tag(AppTab.shop)

            ReviewsView()
                .tabItem { Label("Reviews", systemImage: "quote.bubble.fill") }
                .tag(AppTab.reviews)

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle.fill") }
                .tag(AppTab.profile)
        }
        .sheet(item: $router.card) { milestone in
            MilestoneDetail(milestone: milestone)
                .presentationDetents([.fraction(0.7), .large])
                .presentationBackground(Color.appBackground)
                .presentationDragIndicator(.visible)
        }
        .environment(router)
        .tint(Color.accent)
        .font(.brand(.body))
        .foregroundStyle(Color.ink)
    }
}

#Preview {
    ContentView()
        .environment(ProgressStore())
}
