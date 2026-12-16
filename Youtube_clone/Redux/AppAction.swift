//
//  AppAction.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Every action in the app. Feature actions are wrapped, e.g. .home(.onAppear).
enum AppAction {
    case tabSelected(AppTab)
    case accountShown(Bool)
    case videoOpened(Video)
    case videoClosed

    case home(HomeAction)
    case shorts(ShortsAction)
    case subscriptions(SubscriptionsAction)
    case library(LibraryAction)
    case account(AccountAction)
    case videoDetail(VideoDetailAction)
}
