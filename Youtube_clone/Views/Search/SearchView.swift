//
//  SearchView.swift
//  Youtube_clone
//
//  Created by sachin on 17/12/26.
//

import SwiftUI

struct SearchView: View {
    var onBackTapped: () -> Void = {}

    @State private var query = ""
    @FocusState private var isFieldFocused: Bool

    private let recentSearches = ["swiftui animation", "figma auto layout", "ios 27 features"]

    var body: some View {
        VStack(spacing: 0) {
            searchBar

            ScrollView {
                if query.isEmpty {
                    recentList
                } else {
                    resultsList
                }
            }
        }
        .onAppear { isFieldFocused = true }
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
                TextField("Search", text: $query)
                    .focused($isFieldFocused)
                    .submitLabel(.search)

                if !query.isEmpty {
                    Button { query = "" } label: {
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

    // Shown while the field is empty
    private var recentList: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(recentSearches, id: \.self) { term in
                HStack(spacing: 16) {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundStyle(.secondary)
                    Text(term)
                    Spacer()
                    Image(systemName: "arrow.up.left")
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
    }

    // Shown once something is typed (placeholder cards for now)
    private var resultsList: some View {
        LazyVStack(spacing: 24) {
            ForEach(0..<3, id: \.self) { _ in
                VideoCardView(
                    title: "Result for \"\(query)\"",
                    channelName: "Channel",
                    views: "1K views",
                    uploadedAgo: "1 day ago",
                    duration: "10:00"
                )
            }
        }
        .padding(.top, 8)
    }
}

#Preview {
    SearchView()
}
