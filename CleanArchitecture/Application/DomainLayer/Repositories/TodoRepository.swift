import Foundation

protocol TodoRepositoryProtocol {
    func getTodos() async throws -> [Todo]
}
