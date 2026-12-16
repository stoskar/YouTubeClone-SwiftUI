//
//  ShortReaction.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

/// The like/dislike rule lives in the Domain, not in a ViewModel:
/// a short is liked, disliked or neither, never both.
enum ShortReaction: Equatable {
    case none
    case liked
    case disliked

    func togglingLike() -> ShortReaction {
        self == .liked ? .none : .liked
    }

    func togglingDislike() -> ShortReaction {
        self == .disliked ? .none : .disliked
    }
}
