//
//  ShortsRouter.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import SwiftUI

final class ShortsRouter: ShortsRouterProtocol {
    static func createModule(startShortID: String? = nil) -> ShortsView {
        let state = ShortsViewState()
        let interactor = ShortsInteractor(startShortID: startShortID)
        let router = ShortsRouter()
        let presenter = ShortsPresenter(view: state, interactor: interactor, router: router)
        interactor.presenter = presenter

        return ShortsView(state: state, presenter: presenter)
    }
}
