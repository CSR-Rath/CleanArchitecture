//
//  HomeScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import SwiftUI

struct HomeScreen: View {
    @ObservedObject private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .idle:
                feedContent
            case .loading, .shimmerLoading:
                ProgressView("Loading Feed...")
                    .accessibilityIdentifier("home_loading_view")
            case .failed(let message):
                UIStateMessageView(
                    message: message,
                    leftButton: nil,
                    rightButton: ButtonInfo(title: "Retry") {
                        Task {
                            await viewModel.loadFeed()
                        }
                    },
                    rightButtonAccessibilityIdentifier: "home_retry_button"
                )
            case .failedAction(let message, let leftButton, let rightButton),
                 .info(let message, let leftButton, let rightButton):
                UIStateMessageView(
                    message: message,
                    leftButton: leftButton,
                    rightButton: rightButton
                )
            }
        }
        .navigationTitle("Feed")
        .task {
            await viewModel.loadFeed()
        }
    }

    @ViewBuilder
    private var feedContent: some View {
        if viewModel.items.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "tray")
                    .font(.largeTitle)
                Text("No feed items yet")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            List(viewModel.items) { item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.headline)
                        .accessibilityIdentifier("home_post_title_\(item.id)")
                    Text(item.body)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityIdentifier("home_feed_list")
        }
    }

}
