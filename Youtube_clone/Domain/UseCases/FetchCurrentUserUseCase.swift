//
//  FetchCurrentUserUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct FetchCurrentUserUseCase {
    private let userRepository: UserRepository

    init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }

    func execute() async throws -> User {
        try await userRepository.fetchCurrentUser()
    }
}
