//
//  AppReducer.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

typealias AppStore = Store<AppState, AppAction, AppEnvironment>

/// The root reducer: hands each wrapped action to its feature's reducer,
/// giving it only its own slice of the state.
func appReducer(state: inout AppState, action: AppAction, environment: AppEnvironment) -> Effect<AppAction> {
    switch action {
    case .tabSelected(let tab):
        state.selectedTab = tab
        if tab != .shorts {
            state.shorts.startShortID = nil
        }
        return .none

    case .accountShown(let isShowing):
        state.isShowingAccount = isShowing
        if !isShowing {
            // Closing Account also resets its inner navigation for next time.
            state.account.isShowingSwitcher = false
        }
        return .none

    case .videoOpened(let video):
        state.presentedVideo = video
        state.videoDetail = VideoDetailState()
        return .none

    case .videoClosed:
        state.presentedVideo = nil
        return .none

    // Cross-feature rule: one action updates two slices of state at once.
    // This is easy in Redux because the root reducer sees the whole app state.
    case .home(.shortTapped(let short)):
        state.shorts.startShortID = short.id
        state.selectedTab = .shorts
        return .none

    case .home(let homeAction):
        return homeReducer(state: &state.home, action: homeAction, environment: environment)
            .map(AppAction.home)

    case .shorts(let shortsAction):
        return shortsReducer(state: &state.shorts, action: shortsAction, environment: environment)
            .map(AppAction.shorts)

    case .subscriptions(let subscriptionsAction):
        return subscriptionsReducer(state: &state.subscriptions, action: subscriptionsAction, environment: environment)
            .map(AppAction.subscriptions)

    case .library(let libraryAction):
        return libraryReducer(state: &state.library, action: libraryAction, environment: environment)
            .map(AppAction.library)

    case .account(let accountAction):
        return accountReducer(state: &state.account, action: accountAction, environment: environment)
            .map(AppAction.account)

    case .videoDetail(let videoDetailAction):
        return videoDetailReducer(state: &state.videoDetail, action: videoDetailAction, environment: environment)
            .map(AppAction.videoDetail)
    }
}

extension Store where State == AppState, Action == AppAction, Environment == AppEnvironment {
    /// Builds the app's single store. Also used by #Preview.
    static func makeAppStore(environment: AppEnvironment = AppEnvironment()) -> AppStore {
        AppStore(initialState: AppState(), reducer: appReducer, environment: environment)
    }
}
