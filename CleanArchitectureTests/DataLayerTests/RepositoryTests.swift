import Foundation
import XCTest
@testable import CleanArchitecture

private struct StubNetworkClient: NetworkClientProtocol {
    let responseData: Data

    func request<T: Decodable>(_ urlRequest: URLRequest) async throws -> T {
        try JSONDecoder().decode(T.self, from: responseData)
    }
}

final class RepositoryTests: XCTestCase {
    func testFeedRepositoryMapsDecodedResponses() async throws {
        let responseData = Data(
            #"[{"id":1,"userId":2,"title":"Title","body":"Body"}]"#.utf8
        )
        let repository = FeedRepositoryImpl(
            networkClient: StubNetworkClient(responseData: responseData)
        )

        let items = try await repository.getFeed()

        XCTAssertEqual(items, [FeedItem(id: 1, userId: 2, title: "Title", body: "Body")])
    }

    func testFeedRepositoryPropagatesMalformedResponse() async {
        let responseData = Data(#"[{"id":1,"userId":2,"title":"Title"}]"#.utf8)
        let repository = FeedRepositoryImpl(
            networkClient: StubNetworkClient(responseData: responseData)
        )

        do {
            _ = try await repository.getFeed()
            XCTFail("Expected malformed response to throw")
        } catch is DecodingError {
            // Expected: required response fields are enforced by the DTO.
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testUserRepositoryMapsDecodedResponse() async throws {
        let responseData = Data(
            #"{"id":7,"name":"Test User","email":"test@example.com"}"#.utf8
        )
        let repository = UserRepositoryImpl(
            networkClient: StubNetworkClient(responseData: responseData)
        )

        let user = try await repository.getUser(id: 7)

        XCTAssertEqual(user, User(id: 7, name: "Test User", email: "test@example.com"))
    }

    func testTodoRepositoryMapsDecodedResponses() async throws {
        let responseData = Data(
            #"[{"id":1,"userId":2,"title":"Buy milk","completed":true}]"#.utf8
        )
        let repository = TodoRepositoryImpl(
            networkClient: StubNetworkClient(responseData: responseData)
        )

        let todos = try await repository.getTodos()

        XCTAssertEqual(todos, [Todo(id: 1, userId: 2, title: "Buy milk", completed: true)])
    }
}
