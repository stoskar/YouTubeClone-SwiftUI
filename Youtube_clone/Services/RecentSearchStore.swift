//
//  RecentSearchStore.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import Foundation

/// The contract a ViewModel depends on: "something that can load and save the recent search list".
protocol RecentSearchStore {
    func load() -> [String]
    func save(_ searches: [String])
}

/// Keeps the list in UserDefaults: small, simple data that should survive app restarts.
struct UserDefaultsRecentSearchStore: RecentSearchStore {
    var defaults: UserDefaults = .standard
    private let key = "recentSearches"

    func load() -> [String] {
        defaults.stringArray(forKey: key) ?? []
    }

    func save(_ searches: [String]) {
        defaults.set(searches, forKey: key)
    }
}
