//
//  UserService.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol UserService {
    func fetchCurrentUser() async throws -> User
}

struct MockUserService: UserService {
    private let loader = JSONFileLoader()

    func fetchCurrentUser() async throws -> User {
        try loader.load("user")
    }
}
