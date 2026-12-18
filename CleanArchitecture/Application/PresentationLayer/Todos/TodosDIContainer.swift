@MainActor
final class TodosDIContainer {
    private let repository: TodoRepositoryProtocol

    init() {
        self.repository = TodoRepositoryImpl()
    }

    init(repository: TodoRepositoryProtocol) {
        self.repository = repository
    }

    func makeTodosViewModel() -> TodosViewModel {
        let useCase = GetTodosUseCase(repository: repository)
        return TodosViewModel(getTodosUseCase: useCase)
    }
}
