//
//  AppDIContainer.swift
//  CleanArchitecture
//
//  Created by GitHub Copilot on 12/18/26.
//

@MainActor
final class AppDIContainer {
    private let homeContainer: HomeDIContainer
    private let profileContainer: ProfileDIContainer

    init(
        homeContainer: HomeDIContainer? = nil,
        profileContainer: ProfileDIContainer? = nil
    ) {
        self.homeContainer = homeContainer ?? HomeDIContainer()
        self.profileContainer = profileContainer ?? ProfileDIContainer()
    }

    func makeHomeViewModel() -> HomeViewModel {
        homeContainer.makeHomeViewModel()
    }

    func makeProfileViewModel() -> ProfileViewModel {
        profileContainer.makeProfileViewModel()
    }

    func makeTabViewModels() -> (profile: ProfileViewModel, home: HomeViewModel) {
        (
            profile: profileContainer.makeProfileViewModel(),
            home: homeContainer.makeHomeViewModel()
        )
    }
}
