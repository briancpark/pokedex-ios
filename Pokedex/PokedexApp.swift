import SwiftUI

@main
struct PokedexApp: App {
    @State private var hasLaunched = false

    var body: some Scene {
        WindowGroup {
            if hasLaunched {
                MainTabView()
            } else {
                SplashView {
                    withAnimation(.easeInOut(duration: 0.5)) {
                        hasLaunched = true
                    }
                }
            }
        }
    }
}
