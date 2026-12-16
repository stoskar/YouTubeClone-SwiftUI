//
//  AppState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// The whole app's state in one value: one sub-state per feature.
struct AppState {
    // Navigation is state too, so it lives here instead of in @State inside views.
    var selectedTab: AppTab = .home
    var isShowingAccount = false

    var home = HomeState()
}
