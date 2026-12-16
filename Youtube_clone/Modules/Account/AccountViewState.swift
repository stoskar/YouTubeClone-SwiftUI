//
//  AccountViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view for AccountPresenter: stores what it's told, decides nothing.
@Observable
final class AccountViewState: AccountViewProtocol {
    private(set) var isLoading = false
    private(set) var user: User?
    private(set) var subscriberText = ""
    private(set) var errorMessage: String?
    /// Not private(set): navigationDestination needs a binding, and the system back swipe sets it to false.
    var isShowingSwitcher = false

    var nameText: String { user?.name ?? "" }
    var handleText: String { user?.handle ?? "" }

    func displayLoading(_ isLoading: Bool) {
        self.isLoading = isLoading
    }

    func displayAccount(_ user: User, subscriberText: String) {
        self.user = user
        self.subscriberText = subscriberText
    }

    func displayError(_ message: String?) {
        errorMessage = message
    }

    func showSwitcher() {
        isShowingSwitcher = true
    }

    func hideSwitcher() {
        isShowingSwitcher = false
    }
}
