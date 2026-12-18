//
//  ProfileScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import SwiftUI

struct ProfileScreen: View {
    @ObservedObject private var viewModel: ProfileViewModel
    private let userID: Int

    init(viewModel: ProfileViewModel, userID: Int = 1) {
        self.viewModel = viewModel
        self.userID = userID
    }

    var body: some View {
        Group {
            switch viewModel.state {
            case .loading, .shimmerLoading:
                ProgressView("Loading Profile...")
                    .accessibilityIdentifier("profile_loading_view")
            case .failed(let message):
                UIStateMessageView(
                    message: message,
                    leftButton: nil,
                    rightButton: ButtonInfo(title: "Retry") {
                        Task {
                            await viewModel.loadProfile(userId: userID)
                        }
                    },
                    rightButtonAccessibilityIdentifier: "profile_retry_button"
                )
            case .failedAction(let message, let leftButton, let rightButton),
                 .info(let message, let leftButton, let rightButton):
                UIStateMessageView(
                    message: message,
                    leftButton: leftButton,
                    rightButton: rightButton
                )
            case .idle:
                profileContent
            }
        }
        .navigationTitle("Profile")
        .task {
            await viewModel.loadProfile(userId: userID)
        }
    }

    @ViewBuilder
    private var profileContent: some View {
        if let user = viewModel.user {
            List {
                Section("Details") {
                    Text("Name: \(user.name)")
                        .accessibilityIdentifier("profile_name_text")
                    Text("Email: \(user.email)")
                        .accessibilityIdentifier("profile_email_text")
                }
            }
            .accessibilityIdentifier("profile_details_list")
        } else {
            VStack(spacing: 8) {
                Image(systemName: "person.slash")
                    .font(.largeTitle)
                Text("No profile data")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

}
