//
//  AccountPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol AccountViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayAccount(_ user: User, subscriberText: String)
    func displayError(_ message: String?)
    func showSwitcher()
    func hideSwitcher()
}

final class AccountPresenter {
    private weak var view: AccountViewProtocol?
    private let userService: UserService

    init(view: AccountViewProtocol, userService: UserService = MockUserService()) {
        self.view = view
        self.userService = userService
    }

    // MARK: - Events from the view

    func viewDidLoad() async {
        view?.displayLoading(true)
        defer { view?.displayLoading(false) }

        do {
            let user = try await userService.fetchCurrentUser()
            view?.displayAccount(user, subscriberText: subscriberText(for: user.subscriberCount))
            view?.displayError(nil)
        } catch {
            view?.displayError("Could not load account: \(error.localizedDescription)")
        }
    }

    func didTapProfile() {
        view?.showSwitcher()
    }

    func didCloseSwitcher() {
        view?.hideSwitcher()
    }

    // MARK: - Presentation logic

    private func subscriberText(for count: Int) -> String {
        switch count {
        case 0:
            "No subscribers"
        case 1:
            "1 subscriber"
        default:
            "\(count.formatted(.number.notation(.compactName))) subscribers"
        }
    }
}
