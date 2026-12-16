//
//  VideoDetailViewState.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

/// The passive view for VideoDetailPresenter: stores what it's told, decides nothing.
@Observable
final class VideoDetailViewState: VideoDetailViewProtocol {
    private(set) var metadataText = ""
    private(set) var isSubscribed = false
    private(set) var subscribeButtonTitle = ""

    func displayMetadata(_ text: String) {
        metadataText = text
    }

    func displaySubscription(isSubscribed: Bool, buttonTitle: String) {
        self.isSubscribed = isSubscribed
        subscribeButtonTitle = buttonTitle
    }
}
