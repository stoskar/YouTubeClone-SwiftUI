//
//  AccountFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// MARK: - State

struct AccountState {
    var user: User?
    var isLoading = false
    var errorMessage: String?
    var isShowingSwitcher = false

    // MARK: Selectors

    var nameText: String { user?.name ?? "" }
    var handleText: String { user?.handle ?? "" }

    var subscriberText: String {
        guard let user else { return "" }
        switch user.subscriberCount {
        case 0:
            return "No subscribers"
        case 1:
            return "1 subscriber"
        default:
            return "\(user.subscriberCount.formatted(.number.notation(.compactName))) subscribers"
        }
    }
}

// MARK: - Actions

enum AccountAction {
    case onAppear
    case userLoaded(Result<User, Error>)
    case switcherShown(Bool)
}

// MARK: - Reducer

func accountReducer(state: inout AccountState, action: AccountAction, environment: AppEnvironment) -> Effect<AccountAction> {
    switch action {
    case .onAppear:
        guard state.user == nil else { return .none }
        state.isLoading = true
        return .run {
            do {
                return try await .userLoaded(.success(environment.userService.fetchCurrentUser()))
            } catch {
                return .userLoaded(.failure(error))
            }
        }

    case .userLoaded(.success(let user)):
        state.isLoading = false
        state.user = user
        state.errorMessage = nil
        return .none

    case .userLoaded(.failure(let error)):
        state.isLoading = false
        state.errorMessage = "Could not load account: \(error.localizedDescription)"
        return .none

    case .switcherShown(let isShowing):
        state.isShowingSwitcher = isShowing
        return .none
    }
}
