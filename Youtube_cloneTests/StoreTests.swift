//
//  StoreTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// End to end through the real Store: dispatch an action and wait for the effect's
/// follow-up action to land in the state.
struct StoreTests {
    /// The Store runs effects in a Task, so give it a few turns to finish.
    private func waitUntil(_ condition: () -> Bool) async {
        for _ in 0..<100 where !condition() {
            await Task.yield()
        }
    }

    @Test func dispatchingOnAppearLoadsTheHomeFeed() async {
        let store = AppStore.makeAppStore(environment: .fake(videos: [TestData.video(id: "v")]))

        store.dispatch(.home(.onAppear))
        #expect(store.state.home.isLoading)

        await waitUntil { !store.state.home.isLoading }

        #expect(store.state.home.videos.map(\.id) == ["v"])
        #expect(store.state.home.errorMessage == nil)
    }

    @Test func stateSurvivesWhatViewsForget() async {
        let store = AppStore.makeAppStore(environment: .fake(videos: [TestData.video(id: "v", category: "iOS")]))
        store.dispatch(.home(.onAppear))
        await waitUntil { !store.state.home.isLoading }
        store.dispatch(.home(.categorySelected("iOS")))

        // Switching away and back recreates the view, but the store keeps everything.
        store.dispatch(.tabSelected(.library))
        store.dispatch(.tabSelected(.home))
        store.dispatch(.home(.onAppear))

        #expect(store.state.home.selectedCategory == "iOS")
        #expect(!store.state.home.isLoading)
    }
}
