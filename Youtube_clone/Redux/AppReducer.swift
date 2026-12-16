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
        return .none

    case .accountShown(let isShowing):
        state.isShowingAccount = isShowing
        return .none

    case .videoOpened(let video):
        state.presentedVideo = video
        return .none

    case .videoClosed:
        state.presentedVideo = nil
        return .none

    case .home(let homeAction):
        return homeReducer(state: &state.home, action: homeAction, environment: environment)
            .map(AppAction.home)

    case .shorts(let shortsAction):
        return shortsReducer(state: &state.shorts, action: shortsAction, environment: environment)
            .map(AppAction.shorts)
    }
}

extension Store where State == AppState, Action == AppAction, Environment == AppEnvironment {
    /// Builds the app's single store. Also used by #Preview.
    static func makeAppStore(environment: AppEnvironment = AppEnvironment()) -> AppStore {
        AppStore(initialState: AppState(), reducer: appReducer, environment: environment)
    }
}
