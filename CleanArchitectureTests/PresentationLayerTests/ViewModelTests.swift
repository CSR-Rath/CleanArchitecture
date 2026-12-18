import XCTest
@testable import CleanArchitecture

private struct StubGetFeedUseCase: GetFeedUseCaseProtocol {
    let result: Result<[FeedItem], Error>

    func execute() async throws -> [FeedItem] {
        try result.get()
    }
}

private struct StubGetUserProfileUseCase: GetUserProfileUseCaseProtocol {
    let result: Result<User, Error>

    func execute(userId: Int) async throws -> User {
        try result.get()
    }
}

private struct StubGetTodosUseCase: GetTodosUseCaseProtocol {
    let result: Result<[Todo], Error>

    func execute() async throws -> [Todo] {
        try result.get()
    }
}

@MainActor
final class ViewModelTests: XCTestCase {
    func testHomeViewModelPublishesFeedAfterSuccessfulLoad() async {
        let expectedItems = [FeedItem(id: 1, userId: 2, title: "Title", body: "Body")]
        let viewModel = HomeViewModel(
            getFeedUseCase: StubGetFeedUseCase(result: .success(expectedItems))
        )

        await viewModel.loadFeed()

        XCTAssertEqual(viewModel.items, expectedItems)
        XCTAssertEqual(viewModel.state, .idle)
    }

    func testHomeViewModelPublishesFailureAfterFailedLoad() async {
        let viewModel = HomeViewModel(
            getFeedUseCase: StubGetFeedUseCase(result: .failure(testError))
        )

        await viewModel.loadFeed()

        guard case .failedAction(let message, _, let retryButton) = viewModel.state else {
            return XCTFail("Expected a retryable failure state")
        }
        XCTAssertEqual(message, "Request failed")
        XCTAssertEqual(retryButton.title, "Retry")
        XCTAssertNotNil(retryButton.action)
    }

    func testProfileViewModelPublishesUserAfterSuccessfulLoad() async {
        let expectedUser = User(id: 7, name: "Test User", email: "test@example.com")
        let viewModel = ProfileViewModel(
            getUserProfileUseCase: StubGetUserProfileUseCase(result: .success(expectedUser))
        )

        await viewModel.loadProfile(userId: expectedUser.id)

        XCTAssertEqual(viewModel.user, expectedUser)
        XCTAssertEqual(viewModel.state, .idle)
    }

    func testProfileViewModelPublishesFailureAfterFailedLoad() async {
        let viewModel = ProfileViewModel(
            getUserProfileUseCase: StubGetUserProfileUseCase(result: .failure(testError))
        )

        await viewModel.loadProfile()

        guard case .failedAction(let message, _, let retryButton) = viewModel.state else {
            return XCTFail("Expected a retryable failure state")
        }
        XCTAssertEqual(message, "Request failed")
        XCTAssertEqual(retryButton.title, "Retry")
        XCTAssertNotNil(retryButton.action)
    }

    func testTodosViewModelPublishesTodosAfterSuccessfulLoad() async {
        let expectedTodos = [Todo(id: 1, userId: 2, title: "Buy milk", completed: true)]
        let viewModel = TodosViewModel(
            getTodosUseCase: StubGetTodosUseCase(result: .success(expectedTodos))
        )

        await viewModel.loadTodos()

        XCTAssertEqual(viewModel.todos, expectedTodos)
        XCTAssertEqual(viewModel.state, .idle)
    }

    func testTodosViewModelPublishesRetryableFailure() async {
        let viewModel = TodosViewModel(
            getTodosUseCase: StubGetTodosUseCase(result: .failure(testError))
        )

        await viewModel.loadTodos()

        guard case .failedAction(let message, _, let retryButton) = viewModel.state else {
            return XCTFail("Expected a retryable failure state")
        }
        XCTAssertEqual(message, "Request failed")
        XCTAssertEqual(retryButton.title, "Retry")
        XCTAssertNotNil(retryButton.action)
    }

    private var testError: NSError {
        NSError(
            domain: "ViewModelTests",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: "Request failed"]
        )
    }
}
