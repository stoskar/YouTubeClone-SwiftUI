//
//  AccountViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class AccountViewModel {
    private(set) var user: User?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    var isShowingSwitcher = false

    private let userService: UserService

    init(userService: UserService = MockUserService()) {
        self.userService = userService
    }

    // Ready-to-show text, so the View never has to unwrap the optional user itself.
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

    func load() async {
        isLoading = true
        defer { isLoading = false }

        do {
            user = try await userService.fetchCurrentUser()
            errorMessage = nil
        } catch {
            errorMessage = "Could not load account: \(error.localizedDescription)"
        }
    }

    func showSwitcher() {
        isShowingSwitcher = true
    }

    func closeSwitcher() {
        isShowingSwitcher = false
    }
}
