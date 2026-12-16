//
//  User.swift
//  Youtube_clone
//
//  Created by sachin on 24/11/26.
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let name: String
    let handle: String
    let email: String
    let subscriberCount: Int
}
