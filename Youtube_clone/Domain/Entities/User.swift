//
//  User.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

struct User: Identifiable, Equatable {
    let id: String
    let name: String
    let handle: String
    let email: String
    let subscriberCount: Int
}
