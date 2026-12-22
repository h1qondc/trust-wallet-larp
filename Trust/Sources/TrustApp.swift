import SwiftUI

@main
struct TrustApp: App {
    @StateObject private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .preferredColorScheme(app.themeMode.colorScheme)
        }
    }
}
