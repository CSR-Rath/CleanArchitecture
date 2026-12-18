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
    private let todosContainer: TodosDIContainer

    init(
        homeContainer: HomeDIContainer? = nil,
        profileContainer: ProfileDIContainer? = nil,
        todosContainer: TodosDIContainer? = nil
    ) {
        self.homeContainer = homeContainer ?? HomeDIContainer()
        self.profileContainer = profileContainer ?? ProfileDIContainer()
        self.todosContainer = todosContainer ?? TodosDIContainer()
    }

    func makeHomeViewModel() -> HomeViewModel {
        homeContainer.makeHomeViewModel()
    }

    func makeProfileViewModel() -> ProfileViewModel {
        profileContainer.makeProfileViewModel()
    }

    func makeTodosViewModel() -> TodosViewModel {
        todosContainer.makeTodosViewModel()
    }

    func makeTabViewModels() -> (
        profile: ProfileViewModel,
        home: HomeViewModel,
        todos: TodosViewModel
    ) {
        (
            profile: profileContainer.makeProfileViewModel(),
            home: homeContainer.makeHomeViewModel(),
            todos: todosContainer.makeTodosViewModel()
        )
    }
}
