//
//  FilterVideosByCategoryUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// Business rule with no data access at all: which categories exist,
/// and which videos belong to one. Pure input → output, so it is trivial to unit test.
struct FilterVideosByCategoryUseCase {
    static let allCategory = "All"

    /// "All" first, then each category once, in the order the videos use them.
    func categories(in videos: [Video]) -> [String] {
        var seen: Set<String> = []
        let unique = videos.map(\.category).filter { seen.insert($0).inserted }
        return [Self.allCategory] + unique
    }

    func execute(_ videos: [Video], category: String) -> [Video] {
        if category == Self.allCategory {
            return videos
        }
        return videos.filter { $0.category == category }
    }
}
