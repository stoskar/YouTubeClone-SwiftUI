//
//  SubscriptionsRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

final class SubscriptionsRouter: SubscriptionsRouterProtocol {
    static func createModule(onProfileTapped: @escaping () -> Void = {}) -> SubscriptionsView {
        let state = SubscriptionsViewState()
        let interactor = SubscriptionsInteractor()
        let router = SubscriptionsRouter()
        let presenter = SubscriptionsPresenter(view: state, interactor: interactor, router: router)
        interactor.presenter = presenter

        return SubscriptionsView(state: state, presenter: presenter, router: router, onProfileTapped: onProfileTapped)
    }

    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView {
        AnyView(VideoDetailRouter.createModule(video: video, onCloseTapped: onClose))
    }
}
