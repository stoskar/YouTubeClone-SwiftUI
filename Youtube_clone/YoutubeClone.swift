import SwiftUI

@main struct YoutubeClone: App {
    @State private var showSplash = true
    /// The one store for the whole app, created once and shared through the environment.
    @State private var store = AppStore.makeAppStore()

    var body: some Scene {
        WindowGroup {
            ZStack {
                if showSplash {
                    SplashView()
                        .transition(.opacity)
                } else {
                    MainTabView()
                }
            }
            .environment(store)
            .task {
                try? await Task.sleep(for: .seconds(1.5))
                withAnimation(.easeOut(duration: 0.4)) {
                    showSplash = false
                }
            }
        }
    }
}
