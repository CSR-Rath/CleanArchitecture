//
//  ProfileDIContainer.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import SwiftUI

final class ProfileDIContainer {

    func makeProfileVM() -> ProfileViewModel {
        let repository = UserRepositoryImpl()
        let useCase = GetUserProfileUseCase(repository: repository)
        let viewModel = ProfileViewModel(getUserProfileUseCase: useCase)
        return  viewModel
    }
}
