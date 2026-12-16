//
//  LibraryRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

final class LibraryRouter: LibraryRouterProtocol {
    static func createModule(onProfileTapped: @escaping () -> Void = {}) -> LibraryView {
        let state = LibraryViewState()
        let interactor = LibraryInteractor()
        let router = LibraryRouter()
        let presenter = LibraryPresenter(view: state, interactor: interactor, router: router)
        interactor.presenter = presenter

        return LibraryView(state: state, presenter: presenter, router: router, onProfileTapped: onProfileTapped)
    }

    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView {
        AnyView(VideoDetailRouter.createModule(video: video, onCloseTapped: onClose))
    }
}
