//
//  HomeRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

/// The "R" in VIPER: builds the module and owns navigation out of it.
final class HomeRouter: HomeRouterProtocol {
    /// The module's assembly: creates V, I, P and R and connects them.
    /// Nobody outside the module needs to know these classes exist.
    static func createModule(onProfileTapped: @escaping () -> Void = {}) -> HomeView {
        let state = HomeViewState()
        let interactor = HomeInteractor()
        let router = HomeRouter()
        let presenter = HomePresenter(view: state, interactor: interactor, router: router)
        interactor.presenter = presenter

        return HomeView(state: state, presenter: presenter, router: router, onProfileTapped: onProfileTapped)
    }

    func makeVideoDetailView(for video: Video, onClose: @escaping () -> Void) -> AnyView {
        AnyView(VideoDetailView(video: video, onCloseTapped: onClose))
    }
}
