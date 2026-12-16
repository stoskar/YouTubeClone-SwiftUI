//
//  AccountPresenter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class AccountPresenter {
    private weak var view: AccountViewProtocol?
    private let interactor: AccountInteractorInputProtocol
    private let router: AccountRouterProtocol

    init(view: AccountViewProtocol, interactor: AccountInteractorInputProtocol, router: AccountRouterProtocol) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }
}

// MARK: - View → Presenter

extension AccountPresenter: AccountPresenterProtocol {
    func viewDidLoad() async {
        view?.displayLoading(true)
        await interactor.fetchCurrentUser()
    }

    func didTapProfile() {
        view?.showSwitcher()
    }

    func didCloseSwitcher() {
        view?.hideSwitcher()
    }
}

// MARK: - Interactor → Presenter

extension AccountPresenter: AccountInteractorOutputProtocol {
    func didFetchCurrentUser(_ user: User) {
        view?.displayLoading(false)
        view?.displayAccount(user, subscriberText: subscriberText(for: user.subscriberCount))
        view?.displayError(nil)
    }

    func didFailToFetchCurrentUser(_ error: Error) {
        view?.displayLoading(false)
        view?.displayError("Could not load account: \(error.localizedDescription)")
    }
}

// MARK: - Presentation logic

private extension AccountPresenter {
    func subscriberText(for count: Int) -> String {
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
