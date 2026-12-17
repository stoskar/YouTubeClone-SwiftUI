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
    @State private var showSearch = false
    @State private var startShortID: String?

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeView(
                    onProfileTapped: { showAccount = true },
                    onSearchTapped: { showSearch = true },
                    onShortTapped: { short in
                        startShortID = short.id
                        selectedTab = .shorts
                    }
                )
            case .shorts:
                ShortsView(startShortID: startShortID)
            case .subscriptions:
                SubscriptionsView(
                    onProfileTapped: { showAccount = true },
                    onSearchTapped: { showSearch = true }
                )
            case .library:
                LibraryView(
                    onProfileTapped: { showAccount = true },
                    onSearchTapped: { showSearch = true }
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: selectedTab) { _, newTab in
            if newTab != .shorts {
                startShortID = nil
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomTabBar(selectedTab: $selectedTab, onCreateTapped: {})
        }
        .fullScreenCover(isPresented: $showAccount) {
            NavigationStack {
                AccountView(onCloseTapped: { showAccount = false })
            }
        }
        .fullScreenCover(isPresented: $showSearch) {
            SearchView(onBackTapped: { showSearch = false })
        }
    }
}

#Preview {
    MainTabView()
}
