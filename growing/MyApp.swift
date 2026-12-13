import SwiftUI

@main struct MyApp: App {
    @State private var store = ProgressStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
