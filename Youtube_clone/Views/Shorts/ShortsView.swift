//
//  ShortsView.swift
//  Youtube_clone
//
//  Created by sachin on 29/10/26.
//

import SwiftUI

struct ShortsView: View {
    @Environment(AppStore.self) private var store

    private var state: ShortsState { store.state.shorts }

    var body: some View {
        ZStack(alignment: .top) {
            Color.black
                .ignoresSafeArea()

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(state.orderedShorts) { short in
                        ShortPageView(
                            short: short,
                            likeText: state.likeText(for: short),
                            commentText: state.commentText(for: short),
                            isLiked: state.isLiked(short),
                            isDisliked: state.isDisliked(short),
                            isSubscribed: state.isSubscribed(short),
                            onLikeTapped: { store.dispatch(.shorts(.likeTapped(short))) },
                            onDislikeTapped: { store.dispatch(.shorts(.dislikeTapped(short))) },
                            onSubscribeTapped: { store.dispatch(.shorts(.subscribeTapped(short))) }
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
            store.dispatch(.shorts(.onAppear))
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
        .environment(AppStore.makeAppStore())
}
