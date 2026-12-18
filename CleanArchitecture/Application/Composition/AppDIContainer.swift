//
//  AppDIContainer.swift
//  CleanArchitecture
//
//  Created by GitHub Copilot on 12/18/26.
//

@MainActor
final class AppDIContainer {
    
    // MARK: Use lazy var it waiting initialize
    private lazy var homeContainer = HomeDIContainer()
    private lazy var profileContainer = ProfileDIContainer()
    private lazy var todosContainer = TodosDIContainer()


}

// MARK: Factory mothods
extension AppDIContainer{
    func makeHomeViewModel() -> HomeViewModel {
        homeContainer.makeHomeViewModel()
    }

    func makeProfileViewModel() -> ProfileViewModel {
        profileContainer.makeProfileViewModel()
    }

    func makeTodosViewModel() -> TodosViewModel {
        todosContainer.makeTodosViewModel()
    }

    func makeTabViewModels() -> (profile: ProfileViewModel, home: HomeViewModel, todos: TodosViewModel) {
        (
            profile: profileContainer.makeProfileViewModel(),
            home: homeContainer.makeHomeViewModel(),
            todos: todosContainer.makeTodosViewModel()
        )
    }
}
