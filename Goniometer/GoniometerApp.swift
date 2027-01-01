import SwiftUI

@main struct GoniometerApp: App {
    @StateObject private var app = AppViewModel()
    var body: some Scene {
        WindowGroup {
            Group {
                if app.account == nil { WelcomeView() } else { MainTabView() }
            }
            .environmentObject(app)
            .tint(Theme.sand)
            .preferredColorScheme(app.darkMode ? .dark : .light)
        }
    }
}
