//
//  HomeDIContainer.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import SwiftUI

final class HomeDIContainer {
    
    func makeHomeVM() -> HomeViewModel {
        let repository = FeedRepositoryImpl()
        let useCase = GetFeedUseCase(repository: repository)
        let viewModel = HomeViewModel(getFeedUseCase: useCase)
        return viewModel
    }
}
