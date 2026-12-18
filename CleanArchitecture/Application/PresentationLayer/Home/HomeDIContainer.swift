//
//  HomeDIContainer.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

@MainActor
final class HomeDIContainer {
    private let repository: FeedRepositoryProtocol

    init() {
        self.repository = FeedRepositoryImpl()
    }

    init(repository: FeedRepositoryProtocol) {
        self.repository = repository
    }
    
    func makeHomeViewModel() -> HomeViewModel {
        let useCase = GetFeedUseCase(repository: repository)
        return HomeViewModel(getFeedUseCase: useCase)
    }
}
