//
//  MainTabView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: AppTab = .home
    @State private var showAccount = false
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                // A new ViewModel is built on each redraw, but @State inside
                // HomeView keeps the first one, so the extra copies are just dropped.
                HomeView(
                    viewModel: dependencies.makeHomeViewModel(),
                    onProfileTapped: { showAccount = true }
                )
            case .shorts:
                ShortsView(viewModel: dependencies.makeShortsViewModel())
            case .subscriptions:
                SubscriptionsView(onProfileTapped: { showAccount = true })
            case .library:
                LibraryView(onProfileTapped: { showAccount = true })
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selectedTab: $selectedTab, onCreateTapped: {})
        }
        .fullScreenCover(isPresented: $showAccount) {
            NavigationStack {
                AccountView(onCloseTapped: { showAccount = false })
            }
        }
    }
}

#Preview {
    MainTabView()
}
