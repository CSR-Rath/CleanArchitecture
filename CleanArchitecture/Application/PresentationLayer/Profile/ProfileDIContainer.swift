//
//  ProfileDIContainer.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

@MainActor
final class ProfileDIContainer {
    private let repository: UserRepositoryProtocol

    init() {
        self.repository = UserRepositoryImpl()
    }

    init(repository: UserRepositoryProtocol) {
        self.repository = repository
    }

    func makeProfileViewModel() -> ProfileViewModel {
        let useCase = GetUserProfileUseCase(repository: repository)
        return ProfileViewModel(getUserProfileUseCase: useCase)
    }
}
