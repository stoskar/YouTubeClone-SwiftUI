//
//  AccountRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

final class AccountRouter: AccountRouterProtocol {
    static func createModule(onCloseTapped: @escaping () -> Void = {}) -> AccountView {
        let state = AccountViewState()
        let interactor = AccountInteractor()
        let router = AccountRouter()
        let presenter = AccountPresenter(view: state, interactor: interactor, router: router)
        interactor.presenter = presenter

        return AccountView(state: state, presenter: presenter, router: router, onCloseTapped: onCloseTapped)
    }

    func makeSwitcherView(user: User, subscriberText: String, onClose: @escaping () -> Void) -> AnyView {
        AnyView(AccountSwitcherView(user: user, subscriberText: subscriberText, onCloseTapped: onClose))
    }
}
