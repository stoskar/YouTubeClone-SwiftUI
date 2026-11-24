//
//  VideoDetailController.swift
//  Youtube_clone
//
//  Created by sachin on 24/11/26.
//

import Foundation
import Observation

@Observable
final class VideoDetailController {
    let video: Video
    private(set) var isSubscribed = false

    init(video: Video) {
        self.video = video
    }

    func loadSubscriptionState() {
        guard let url = Bundle.main.url(forResource: "channels", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let channels = try? JSONDecoder().decode([Channel].self, from: data) else {
            return
        }
        isSubscribed = channels.contains { $0.name == video.channelName }
    }

    func didTapSubscribe() {
        isSubscribed.toggle()
    }
}
