//
//  AccountController.swift
//  Youtube_clone
//
//  Created by sachin on 24/11/26.
//

import Foundation
import Observation

@Observable
final class AccountController {
    private(set) var user: User?
    private(set) var errorMessage: String?
    var isShowingSwitcher = false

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

    func loadUser() {
        guard let url = Bundle.main.url(forResource: "user", withExtension: "json") else {
            errorMessage = "user.json not found in the app bundle"
            return
        }

        do {
            let data = try Data(contentsOf: url)
            user = try JSONDecoder().decode(User.self, from: data)
            errorMessage = nil
        } catch {
            errorMessage = "Could not load account: \(error.localizedDescription)"
        }
    }

    func didTapProfile() {
        isShowingSwitcher = true
    }

    func didCloseSwitcher() {
        isShowingSwitcher = false
    }
}
