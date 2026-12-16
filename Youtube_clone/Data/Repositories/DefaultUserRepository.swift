//
//  DefaultUserRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct DefaultUserRepository: UserRepository {
    private let dataSource: LocalJSONDataSource

    init(dataSource: LocalJSONDataSource = LocalJSONDataSource()) {
        self.dataSource = dataSource
    }

    func fetchCurrentUser() async throws -> User {
        let dto: UserDTO = try dataSource.load("user")
        return dto.toDomain()
    }
}
