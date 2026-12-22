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
        BaseView(
            title: "Profile",
            state: $viewModel.state,
            loadingAccessibilityIdentifier: "profile_loading_view"
        ) {
            profileContent
            
            Button("Hello") {
                AppRootManager.shared.setRoot(.login)
            }
        }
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
