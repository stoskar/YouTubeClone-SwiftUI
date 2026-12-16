//
//  VideoDetailFeature.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

// MARK: - State

struct VideoDetailState {
    var isSubscribed = false

    // MARK: Selectors

    var subscribeButtonTitle: String {
        isSubscribed ? "Subscribed" : "Subscribe"
    }
}

// MARK: - Actions

enum VideoDetailAction {
    case onAppear(Video)
    case subscriptionChecked(Bool)
    case subscribeTapped
}

// MARK: - Reducer

func videoDetailReducer(
    state: inout VideoDetailState,
    action: VideoDetailAction,
    environment: AppEnvironment
) -> Effect<VideoDetailAction> {
    switch action {
    case .onAppear(let video):
        return .run {
            // If the channels can't be read, send nothing and keep "not subscribed".
            guard let channels = try? await environment.channelService.fetchSubscribedChannels() else { return nil }
            return .subscriptionChecked(channels.contains { $0.name == video.channelName })
        }

    case .subscriptionChecked(let isSubscribed):
        state.isSubscribed = isSubscribed
        return .none

    case .subscribeTapped:
        state.isSubscribed.toggle()
        return .none
    }
}
