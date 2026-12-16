//
//  VideoDetailRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

final class VideoDetailRouter: VideoDetailRouterProtocol {
    /// Other modules' routers call this to open video detail,
    /// so they never need to know its Interactor or Presenter.
    static func createModule(video: Video, onCloseTapped: @escaping () -> Void = {}) -> VideoDetailView {
        let state = VideoDetailViewState()
        let interactor = VideoDetailInteractor(video: video)
        let router = VideoDetailRouter()
        let presenter = VideoDetailPresenter(view: state, interactor: interactor, router: router, video: video)
        interactor.presenter = presenter
        presenter.prepareView()

        return VideoDetailView(video: video, state: state, presenter: presenter, onCloseTapped: onCloseTapped)
    }
}
