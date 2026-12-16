//
//  UserDTO.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct UserDTO: Decodable {
    let id: String
    let name: String
    let handle: String
    let email: String
    let subscriberCount: Int

    func toDomain() -> User {
        User(id: id, name: name, handle: handle, email: email, subscriberCount: subscriberCount)
    }
}
