//
//  MainTabView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        Group {
            switch store.state.selectedTab {
            case .home:
                HomeView(onProfileTapped: { store.dispatch(.accountShown(true)) })
            case .shorts:
                ShortsView()
            case .subscriptions:
                SubscriptionsView(onProfileTapped: { store.dispatch(.accountShown(true)) })
            case .library:
                LibraryView(onProfileTapped: { store.dispatch(.accountShown(true)) })
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .fullScreenCover(item: store.binding(get: \.presentedVideo, send: { _ in AppAction.videoClosed })) { video in
            VideoDetailView(video: video, onCloseTapped: { store.dispatch(.videoClosed) })
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(
                selectedTab: store.binding(get: \.selectedTab, send: AppAction.tabSelected),
                onCreateTapped: {}
            )
        }
        .fullScreenCover(isPresented: store.binding(get: \.isShowingAccount, send: AppAction.accountShown)) {
            NavigationStack {
                AccountView(onCloseTapped: { store.dispatch(.accountShown(false)) })
            }
        }
    }
}

#Preview {
    MainTabView()
        .environment(AppStore.makeAppStore())
}
