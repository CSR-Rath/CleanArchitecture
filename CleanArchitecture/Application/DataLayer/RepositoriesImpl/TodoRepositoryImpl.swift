import Foundation

final class TodoRepositoryImpl: TodoRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
    }

    func getTodos() async throws -> [Todo] {
        let request = try RequestBuilder.makeRequest(path: .todos)
        let dtos: [TodoDTO] = try await networkClient.request(request)
        return dtos.map(TodoMapper.mapToDomain)
    }
}
