//
//  ShortsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct ShortsView: View {
    @State private var viewModel: ShortsViewModel

    init(viewModel: ShortsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(viewModel.shorts) { short in
                        ShortPageView(
                            short: short,
                            likeText: viewModel.likeText(for: short),
                            commentText: viewModel.commentText(for: short),
                            isLiked: viewModel.isLiked(short),
                            isDisliked: viewModel.isDisliked(short),
                            isSubscribed: viewModel.isSubscribed(short),
                            onLikeTapped: { viewModel.toggleLike(short) },
                            onDislikeTapped: { viewModel.toggleDislike(short) },
                            onSubscribeTapped: { viewModel.toggleSubscribe(short) }
                        )
                        .containerRelativeFrame([.horizontal, .vertical])
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.white)
                    .padding(16)
                    .frame(maxHeight: .infinity)
            }

            topBar
        }
        .foregroundStyle(.white)
        .task {
            await viewModel.load()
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
    ShortsView(viewModel: AppDependencies().makeShortsViewModel())
}
