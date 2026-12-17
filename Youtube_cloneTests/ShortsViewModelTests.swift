//
//  ShortsViewModelTests.swift
//  Youtube_cloneTests
//
//  Created by sachin on 16/12/26.
//

import Testing
@testable import Youtube_clone

struct ShortsViewModelTests {
    private let shorts = ["s1", "s2", "s3"].map { TestData.short(id: $0) }

    private func loadedViewModel(startShortID: String? = nil) async -> ShortsViewModel {
        let viewModel = ShortsViewModel(startShortID: startShortID, videoService: FakeVideoService(shorts: shorts))
        await viewModel.load()
        return viewModel
    }

    @Test func tappedShortPlaysFirst() async {
        let viewModel = await loadedViewModel(startShortID: "s2")

        #expect(viewModel.shorts.map(\.id) == ["s2", "s3", "s1"])
    }

    @Test func likeTextIsFormattedAndCountsYourLike() async {
        let viewModel = await loadedViewModel()
        let short = shorts[0] // likeCount 999

        #expect(viewModel.likeText(for: short) == "999")

        viewModel.toggleLike(short)

        #expect(viewModel.likeText(for: short) == "1K")
        #expect(viewModel.commentText(for: short) == "1.5K")
    }

    @Test func likeAndDislikeCancelEachOther() async {
        let viewModel = await loadedViewModel()
        let short = shorts[0]

        viewModel.toggleLike(short)
        viewModel.toggleDislike(short)

        #expect(viewModel.isDisliked(short))
        #expect(!viewModel.isLiked(short))
    }

    @Test func subscribeToggles() async {
        let viewModel = await loadedViewModel()
        let short = shorts[0]

        viewModel.toggleSubscribe(short)

        #expect(viewModel.isSubscribed(short))
    }
}
