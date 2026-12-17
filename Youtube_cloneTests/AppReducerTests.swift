//
//  AppReducerTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

/// The root reducer sees the whole app state, so rules that cross features are tested here.
struct AppReducerTests {
    @Test func tappingAHomeShortSwitchesTabAndSetsTheStartShort() {
        var state = AppState()

        _ = appReducer(state: &state, action: .home(.shortTapped(TestData.short(id: "s2"))), environment: .fake())

        #expect(state.selectedTab == .shorts)
        #expect(state.shorts.startShortID == "s2")
    }

    @Test func leavingShortsClearsTheStartShort() {
        var state = AppState()
        state.shorts.startShortID = "s2"

        _ = appReducer(state: &state, action: .tabSelected(.library), environment: .fake())

        #expect(state.selectedTab == .library)
        #expect(state.shorts.startShortID == nil)
    }

    @Test func openingAVideoResetsTheDetailState() {
        var state = AppState()
        state.videoDetail.isSubscribed = true

        _ = appReducer(state: &state, action: .videoOpened(TestData.video(id: "v")), environment: .fake())

        #expect(state.presentedVideo?.id == "v")
        #expect(!state.videoDetail.isSubscribed)

        _ = appReducer(state: &state, action: .videoClosed, environment: .fake())
        #expect(state.presentedVideo == nil)
    }

    @Test func closingAccountAlsoClosesTheSwitcher() {
        var state = AppState()
        state.isShowingAccount = true
        state.account.isShowingSwitcher = true

        _ = appReducer(state: &state, action: .accountShown(false), environment: .fake())

        #expect(!state.isShowingAccount)
        #expect(!state.account.isShowingSwitcher)
    }

    @Test func featureActionsOnlyChangeTheirOwnSlice() {
        var state = AppState()

        _ = appReducer(state: &state, action: .home(.categorySelected("iOS")), environment: .fake())

        #expect(state.home.selectedCategory == "iOS")
        #expect(state.selectedTab == .home)
        #expect(state.shorts.startShortID == nil)
    }
}
