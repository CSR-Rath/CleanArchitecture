import Foundation
import Combine

@MainActor
final class TodosViewModel: ObservableObject {
    @Published private(set) var todos: [Todo] = []
    @Published private(set) var state: UIState = .idle

    private let getTodosUseCase: GetTodosUseCaseProtocol

    init(getTodosUseCase: GetTodosUseCaseProtocol) {
        self.getTodosUseCase = getTodosUseCase
    }

    func loadTodos() async {
        guard state != .loading else { return }
        state = .loading

        do {
            todos = try await getTodosUseCase.execute()
            state = .idle
        } catch {
            state = .failed(error)
        }
    }
}
