//
//  AccountContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

protocol AccountViewProtocol: AnyObject {
    func displayLoading(_ isLoading: Bool)
    func displayAccount(_ user: User, subscriberText: String)
    func displayError(_ message: String?)
    func showSwitcher()
    func hideSwitcher()
}

protocol AccountPresenterProtocol: AnyObject {
    func viewDidLoad() async
    func didTapProfile()
    func didCloseSwitcher()
}

protocol AccountInteractorInputProtocol: AnyObject {
    func fetchCurrentUser() async
}

protocol AccountInteractorOutputProtocol: AnyObject {
    func didFetchCurrentUser(_ user: User)
    func didFailToFetchCurrentUser(_ error: Error)
}

protocol AccountRouterProtocol: AnyObject {
    func makeSwitcherView(user: User, subscriberText: String, onClose: @escaping () -> Void) -> AnyView
}
