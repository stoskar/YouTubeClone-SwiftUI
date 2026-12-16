//
//  VideoDetailViewModel.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation
import Observation

@Observable
final class VideoDetailViewModel {
    let video: Video
    private(set) var isSubscribed = false

    private let checkSubscription: CheckSubscriptionUseCase

    init(video: Video, checkSubscription: CheckSubscriptionUseCase) {
        self.video = video
        self.checkSubscription = checkSubscription
    }

    var metadataText: String {
        "\(video.views) · \(video.uploadedAgo)"
    }

    var subscribeButtonTitle: String {
        isSubscribed ? "Subscribed" : "Subscribe"
    }

    func load() async {
        // If the channels can't be read, keep the default "not subscribed".
        guard let subscribed = try? await checkSubscription.execute(for: video) else { return }
        isSubscribed = subscribed
    }

    func toggleSubscribe() {
        isSubscribed.toggle()
    }
}
