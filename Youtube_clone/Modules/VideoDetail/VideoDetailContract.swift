//
//  VideoDetailContract.swift
//  Youtube_clone
//
//  Created by sachin on 16/12/26.
//

import Foundation

protocol VideoDetailViewProtocol: AnyObject {
    func displayMetadata(_ text: String)
    func displaySubscription(isSubscribed: Bool, buttonTitle: String)
}

protocol VideoDetailPresenterProtocol: AnyObject {
    func prepareView()
    func viewDidLoad() async
    func didTapSubscribe()
}

protocol VideoDetailInteractorInputProtocol: AnyObject {
    func fetchSubscriptionState() async
}

protocol VideoDetailInteractorOutputProtocol: AnyObject {
    func didFetchSubscriptionState(isSubscribed: Bool)
}

protocol VideoDetailRouterProtocol: AnyObject {}
