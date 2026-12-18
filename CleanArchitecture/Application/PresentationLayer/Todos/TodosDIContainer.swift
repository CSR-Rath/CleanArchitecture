@MainActor
final class TodosDIContainer {
    private let repository: TodoRepositoryProtocol

    init(repository: TodoRepositoryProtocol = TodoRepositoryImpl()) {
        self.repository = repository
    }

    func makeTodosViewModel() -> TodosViewModel {
        let useCase = GetTodosUseCase(repository: repository)
        return TodosViewModel(getTodosUseCase: useCase)
    }
}
