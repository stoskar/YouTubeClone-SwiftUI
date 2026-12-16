//
//  AccountView.swift
//  Youtube_clone
//
//  Created by sachin on 03/11/26.
//

import SwiftUI

struct AccountView: View {
    var onCloseTapped: () -> Void = {}

    @State private var state: AccountViewState
    private let presenter: AccountPresenterProtocol
    private let router: AccountRouterProtocol

    /// Called only by AccountRouter.createModule.
    init(
        state: AccountViewState,
        presenter: AccountPresenterProtocol,
        router: AccountRouterProtocol,
        onCloseTapped: @escaping () -> Void = {}
    ) {
        _state = State(initialValue: state)
        self.presenter = presenter
        self.router = router
        self.onCloseTapped = onCloseTapped
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let errorMessage = state.errorMessage {
                        Text(errorMessage)
                            .foregroundStyle(.secondary)
                            .padding(16)
                    }

                    profileSection

                    menuGroup {
                        menuRow(icon: "person.crop.square", title: "Your channel")
                        menuRow(icon: "theatermasks", title: "Turn on Incognito")
                        menuRow(icon: "person.badge.plus", title: "Add account")
                    }

                    Divider()

                    menuGroup {
                        menuRow(icon: "play.rectangle", title: "Get Premium")
                        menuRow(icon: "dollarsign.circle", title: "Purchases and memberships")
                        menuRow(icon: "chart.bar", title: "Time watched")
                        menuRow(icon: "lock.shield", title: "Your data")
                    }

                    Divider()

                    menuGroup {
                        menuRow(icon: "gearshape", title: "Settings")
                        menuRow(icon: "questionmark.circle", title: "Help & feedback")
                    }

                    Divider()

                    menuGroup {
                        menuRow(icon: "play.square.fill", title: "Studio", iconColor: .red)
                        menuRow(icon: "play.circle.fill", title: "Music", iconColor: .red)
                    }

                    footer
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(isPresented: $state.isShowingSwitcher) {
            if let user = state.user {
                router.makeSwitcherView(
                    user: user,
                    subscriberText: state.subscriberText,
                    onClose: { presenter.didCloseSwitcher() }
                )
            }
        }
        .task {
            await presenter.viewDidLoad()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 16) {
            Button(action: onCloseTapped) {
                Image(systemName: "xmark")
                    .font(.system(size: 20))
            }
            .foregroundStyle(.primary)

            Text("Accounts")
                .font(.system(size: 20, weight: .semibold))

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Profile

    private var profileSection: some View {
        Button {
            presenter.didTapProfile()
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Circle()
                    .fill(Color(.secondarySystemBackground))
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 4) {
                    Text(state.nameText)
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(.primary)

                    Text(state.handleText)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)

                    Text("Manage your account")
                        .font(.system(size: 15))
                        .foregroundStyle(.blue)
                        .padding(.top, 4)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }

    // MARK: - Menu

    private func menuGroup<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(.vertical, 8)
    }

    private func menuRow(icon: String, title: String, iconColor: Color = .primary, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(iconColor)
                    .frame(width: 24)

                Text(title)
                    .font(.system(size: 16))
                    .foregroundStyle(.primary)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(spacing: 8) {
            Button("Privacy Policy") {}
            Text("·")
            Button("Terms of Service") {}
        }
        .font(.system(size: 13))
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

#Preview {
    NavigationStack {
        AccountRouter.createModule()
    }
}
