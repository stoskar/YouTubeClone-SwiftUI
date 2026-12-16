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
    @State private var startShortID: String?
    @Environment(\.dependencies) private var dependencies

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                // A new ViewModel is built on each redraw, but @State inside
                // HomeView keeps the first one, so the extra copies are just dropped.
                HomeView(
                    viewModel: dependencies.makeHomeViewModel(),
                    onProfileTapped: { showAccount = true },
                    onShortTapped: { short in
                        startShortID = short.id
                        selectedTab = .shorts
                    }
                )
            case .shorts:
                ShortsView(viewModel: dependencies.makeShortsViewModel(startShortID: startShortID))
            case .subscriptions:
                SubscriptionsView(
                    viewModel: dependencies.makeSubscriptionsViewModel(),
                    onProfileTapped: { showAccount = true }
                )
            case .library:
                LibraryView(
                    viewModel: dependencies.makeLibraryViewModel(),
                    onProfileTapped: { showAccount = true }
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
                AccountView(
                    viewModel: dependencies.makeAccountViewModel(),
                    onCloseTapped: { showAccount = false }
                )
            }
        }
    }
}

#Preview {
    MainTabView()
}
