//
//  ShortsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct ShortsView: View {
    @State private var state: ShortsViewState
    @State private var presenter: ShortsPresenter

    init(startShortID: String? = nil) {
        let state = ShortsViewState()
        _state = State(initialValue: state)
        _presenter = State(initialValue: ShortsPresenter(view: state, startShortID: startShortID))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(state.items) { item in
                        ShortPageView(
                            short: item.short,
                            likeText: item.likeText,
                            commentText: item.commentText,
                            isLiked: item.isLiked,
                            isDisliked: item.isDisliked,
                            isSubscribed: item.isSubscribed,
                            onLikeTapped: { presenter.didTapLike(item.short) },
                            onDislikeTapped: { presenter.didTapDislike(item.short) },
                            onSubscribeTapped: { presenter.didTapSubscribe(item.short) }
                        )
                        .containerRelativeFrame([.horizontal, .vertical])
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)

            if let errorMessage = state.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.white)
                    .padding(16)
                    .frame(maxHeight: .infinity)
            }

            topBar
        }
        .foregroundStyle(.white)
        .task {
            await presenter.viewDidLoad()
        }
    }

    private var topBar: some View {
        HStack(spacing: 24) {
            Spacer()
            Image(systemName: "magnifyingglass")
            Image(systemName: "camera")
            Image(systemName: "ellipsis")
                .rotationEffect(.degrees(90))
        }
        .font(.system(size: 20))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

#Preview {
    ShortsView()
}
