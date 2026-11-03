//
//  AccountSwitcherView.swift
//  Youtube_clone
//
//  Created by sachin on 03/11/26.
//

import SwiftUI

struct AccountSwitcherView: View {
    @Environment(\.dismiss) private var dismiss

    var onEditChannelTapped: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            accountInfo

            Divider()

            currentAccount

            Divider()

            VStack(alignment: .leading, spacing: 0) {
                menuRow(icon: "person.badge.plus", title: "Add account")
                menuRow(icon: "rectangle.portrait.and.arrow.right", title: "Use app signed out")
                menuRow(icon: "person.badge.gearshape", title: "Manage accounts on this device")
            }
            .padding(.vertical, 8)

            Spacer()
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 16) {
            Button {
                dismiss()
            } label: {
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

    // MARK: - Account info

    private var accountInfo: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Kola Bear")
                .font(.system(size: 16))

            Text("kolabear@example.com")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Current account

    private var currentAccount: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(Color(.secondarySystemBackground))
                .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text("Kola Bear")
                    .font(.system(size: 17, weight: .medium))

                Text("@user-fb8pr4rj12")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)

                Text("No subscribers")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)

                Button("Edit channel", action: onEditChannelTapped)
                    .font(.system(size: 14))
                    .foregroundStyle(.blue)
                    .padding(.top, 8)
            }

            Spacer()

            Image(systemName: "checkmark")
                .font(.system(size: 18))
                .padding(.top, 10)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    // MARK: - Menu

    private func menuRow(icon: String, title: String, action: @escaping () -> Void = {}) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .frame(width: 24)

                Text(title)
                    .font(.system(size: 15))

                Spacer()
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        AccountSwitcherView()
    }
}
