import Foundation

protocol GetTodosUseCaseProtocol {
    func execute() async throws -> [Todo]
}

final class GetTodosUseCase: GetTodosUseCaseProtocol {
    private let repository: TodoRepositoryProtocol

    init(repository: TodoRepositoryProtocol) {
        self.repository = repository
    }

    func execute() async throws -> [Todo] {
        try await repository.getTodos()
    }
}
