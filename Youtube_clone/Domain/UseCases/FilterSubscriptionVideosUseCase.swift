//
//  FilterSubscriptionVideosUseCase.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

enum SubscriptionFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case continueWatching = "Continue watching"
    case unwatched = "Unwatched"

    var id: String { rawValue }
}

/// What "Today", "Continue watching" and "Unwatched" mean is a business rule,
/// so it lives in the Domain where it can be tested without any UI.
struct FilterSubscriptionVideosUseCase {
    func execute(_ videos: [Video], filter: SubscriptionFilter) -> [Video] {
        switch filter {
        case .all:
            videos
        case .today:
            videos.filter { $0.uploadedToday }
        case .continueWatching:
            videos.filter { $0.watchProgress > 0 && $0.watchProgress < 1 }
        case .unwatched:
            videos.filter { $0.watchProgress == 0 }
        }
    }
}
