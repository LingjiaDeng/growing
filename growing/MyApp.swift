import SwiftUI

@main struct MyApp: App {
    @State private var store = ProgressStore()

    init() {
        Theme.setUp()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
