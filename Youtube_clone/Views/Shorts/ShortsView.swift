//
//  ShortsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct ShortsView: View {
    @State private var controller: ShortsController

    init(startShortID: String? = nil) {
        _controller = State(initialValue: ShortsController(startShortID: startShortID))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(controller.shorts) { short in
                        ShortPageView(
                            short: short,
                            likeCount: controller.likeCount(for: short),
                            isLiked: controller.isLiked(short),
                            isDisliked: controller.isDisliked(short),
                            isSubscribed: controller.isSubscribed(short),
                            onLikeTapped: { controller.toggleLike(short) },
                            onDislikeTapped: { controller.toggleDislike(short) },
                            onSubscribeTapped: { controller.toggleSubscribe(short) }
                        )
                        .containerRelativeFrame([.horizontal, .vertical])
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)

            if let errorMessage = controller.errorMessage {
                Text(errorMessage)
                    .foregroundStyle(.white)
                    .padding(16)
                    .frame(maxHeight: .infinity)
            }

            topBar
        }
        .foregroundStyle(.white)
        .task {
            controller.loadShorts()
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
