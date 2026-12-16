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

    var body: some View {
        Group {
            switch selectedTab {
            case .home:
                HomeRouter.createModule(
                    onProfileTapped: { showAccount = true },
                    onShortTapped: { short in
                        startShortID = short.id
                        selectedTab = .shorts
                    }
                )
            case .shorts:
                ShortsRouter.createModule(startShortID: startShortID)
            case .subscriptions:
                SubscriptionsRouter.createModule(onProfileTapped: { showAccount = true })
            case .library:
                LibraryRouter.createModule(onProfileTapped: { showAccount = true })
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
                AccountRouter.createModule(onCloseTapped: { showAccount = false })
            }
        }
    }
}

#Preview {
    MainTabView()
}
