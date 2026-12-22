//
//  AppDIContainer.swift
//  CleanArchitecture
//
//  Created by GitHub Copilot on 12/18/26.
//

import Foundation

@MainActor
final class AppDIContainer {
    private let homeContainer: HomeDIContainer
    private let profileContainer: ProfileDIContainer
    private let todosContainer: TodosDIContainer

    init(
        feedRepository: FeedRepositoryProtocol = FeedRepositoryImpl(),
        userRepository: UserRepositoryProtocol = UserRepositoryImpl(),
        todoRepository: TodoRepositoryProtocol = TodoRepositoryImpl()
    ) {
        if ProcessInfo.processInfo.arguments.contains("-UI_TESTING") {
            homeContainer = HomeDIContainer(repository: UITestFeedRepository())
            profileContainer = ProfileDIContainer(repository: UITestUserRepository())
            todosContainer = TodosDIContainer(repository: UITestTodoRepository())
        } else {
            homeContainer = HomeDIContainer(repository: feedRepository)
            profileContainer = ProfileDIContainer(repository: userRepository)
            todosContainer = TodosDIContainer(repository: todoRepository)
        }
    }
}

private struct UITestFeedRepository: FeedRepositoryProtocol {
    func getFeed() async throws -> [FeedItem] {
        [
            FeedItem(id: 1, userId: 1, title: "Test Post", body: "UI test feed body")
        ]
    }
}

private struct UITestUserRepository: UserRepositoryProtocol {
    func getUser(id: Int) async throws -> User {
        User(id: id, name: "Test User", email: "test@example.com")
    }
}

private struct UITestTodoRepository: TodoRepositoryProtocol {
    func getTodos() async throws -> [Todo] {
        [
            Todo(id: 1, userId: 1, title: "Test Todo", completed: false)
        ]
    }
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
