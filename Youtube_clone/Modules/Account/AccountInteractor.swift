//
//  AccountInteractor.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

final class AccountInteractor: AccountInteractorInputProtocol {
    weak var presenter: AccountInteractorOutputProtocol?
    private let userService: UserService

    init(userService: UserService = MockUserService()) {
        self.userService = userService
    }

    func fetchCurrentUser() async {
        do {
            let user = try await userService.fetchCurrentUser()
            presenter?.didFetchCurrentUser(user)
        } catch {
            presenter?.didFailToFetchCurrentUser(error)
        }
    }
}
