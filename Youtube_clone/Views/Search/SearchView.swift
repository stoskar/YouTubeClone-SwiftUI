//
//  SearchView.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import SwiftUI

struct SearchView: View {
    var onBackTapped: () -> Void = {}

    @State private var viewModel = SearchViewModel()
    @FocusState private var isFieldFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            searchBar

            if viewModel.isShowingRecents {
                if viewModel.recentSearches.isEmpty {
                    noRecentsView
                } else {
                    recentList
                }
            } else {
                ScrollView {
                    if viewModel.showsNoResults {
                        noResultsView
                    } else {
                        resultsList
                    }
                }
            }
        }
        .onAppear { isFieldFocused = true }
        .task { await viewModel.load() }
        .task(id: viewModel.query) { await viewModel.queryChanged() }
        .fullScreenCover(item: $viewModel.selectedVideo) { video in
            VideoDetailView(video: video, onCloseTapped: { viewModel.closeVideo() })
        }
    }

    // Back arrow + rounded text field with a clear button
    private var searchBar: some View {
        HStack(spacing: 12) {
            Button(action: onBackTapped) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20))
            }
            .buttonStyle(.plain)

            HStack {
                TextField("Search", text: $viewModel.query)
                    .focused($isFieldFocused)
                    .submitLabel(.search)
                    .onSubmit { viewModel.submit() }

                if !viewModel.query.isEmpty {
                    Button { viewModel.clearQuery() } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.secondarySystemBackground))
            .clipShape(Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // Shown while the field is empty. A List, because swipe-to-delete only works in a List.
    private var recentList: some View {
        List {
            ForEach(viewModel.recentSearches, id: \.self) { term in
                HStack(spacing: 16) {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundStyle(.secondary)
                    Text(term)
                    Spacer()
                    Button { viewModel.fillQuery(with: term) } label: {
                        Image(systemName: "arrow.up.left")
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.borderless) // keeps the arrow separate from the row tap
                }
                .contentShape(Rectangle()) // the whole row is tappable, not just the text
                .onTapGesture { viewModel.selectRecent(term) }
            }
            .onDelete { viewModel.removeRecents(at: $0) }
        }
        .listStyle(.plain)
    }

    // Shown when something is typed and videos match
    private var resultsList: some View {
        LazyVStack(spacing: 24) {
            ForEach(viewModel.results) { video in
                VideoCardView(
                    title: video.title,
                    channelName: video.channelName,
                    views: video.views,
                    uploadedAgo: video.uploadedAgo,
                    duration: video.duration,
                    onTapped: { viewModel.selectVideo(video) }
                )
            }
        }
        .padding(.top, 8)
    }

    // Shown on first launch, before anything has been searched
    private var noRecentsView: some View {
        VStack(spacing: 8) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("Your searches will appear here")
                .foregroundStyle(.secondary)
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .padding(.top, 80)
    }

    // Shown when something is typed but nothing matches
    private var noResultsView: some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundStyle(.secondary)
            Text("No results for \"\(viewModel.query)\"")
                .font(.headline)
            Text("Try different keywords")
                .foregroundStyle(.secondary)
        }
        .padding(.top, 80)
    }
}

#Preview {
    SearchView()
}
