//
//  UserRepository.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol UserRepository {
    func fetchCurrentUser() async throws -> User
}
