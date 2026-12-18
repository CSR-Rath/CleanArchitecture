import Foundation
import XCTest
@testable import CleanArchitecture

private typealias StubResponseHandler = (URLRequest) throws -> (Int, Data)

private final class StubResponseHandlerStorage: @unchecked Sendable {
    private let lock = NSLock()
    private var handler: StubResponseHandler?

    func set(_ handler: StubResponseHandler?) {
        lock.lock()
        defer { lock.unlock() }
        self.handler = handler
    }

    func get() -> StubResponseHandler? {
        lock.lock()
        defer { lock.unlock() }
        return handler
    }
}

private final class StubURLProtocol: URLProtocol {
    private static let handlerStorage = StubResponseHandlerStorage()

    static func setHandler(_ handler: StubResponseHandler?) {
        handlerStorage.set(handler)
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        do {
            guard
                let handler = Self.handlerStorage.get(),
                let url = request.url
            else {
                throw NetworkError.invalidResponse
            }

            let (statusCode, data) = try handler(request)
            guard let response = HTTPURLResponse(
                url: url,
                statusCode: statusCode,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            ) else {
                throw NetworkError.invalidResponse
            }

            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

private struct TestResponse: Decodable, Equatable {
    let value: Int
}

final class NetworkClientTests: XCTestCase {
    func testDecodesSuccessfulResponse() async throws {
        let body = Data(#"{"value":7}"#.utf8)
        StubURLProtocol.setHandler { _ in (200, body) }
        defer { StubURLProtocol.setHandler(nil) }

        let response: TestResponse = try await makeClient().request(makeRequest())

        XCTAssertEqual(response, TestResponse(value: 7))
    }

    func testMapsHTTPErrorStatusAndBody() async throws {
        let body = Data(#"{"error":"unavailable"}"#.utf8)
        StubURLProtocol.setHandler { _ in (503, body) }
        defer { StubURLProtocol.setHandler(nil) }

        do {
            let _: TestResponse = try await makeClient().request(makeRequest())
            XCTFail("Expected an HTTP error")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .httpError(statusCode: 503, data: body))
        }
    }

    func testSupportsEmptySuccessfulResponse() async throws {
        StubURLProtocol.setHandler { _ in (204, Data()) }
        defer { StubURLProtocol.setHandler(nil) }

        let _: EmptyResponse = try await makeClient().request(makeRequest())
    }

    func testMapsConnectivityFailure() async throws {
        StubURLProtocol.setHandler { _ in
            throw URLError(.notConnectedToInternet)
        }
        defer { StubURLProtocol.setHandler(nil) }

        do {
            let _: TestResponse = try await makeClient().request(makeRequest())
            XCTFail("Expected a connectivity error")
        } catch let error as NetworkError {
            XCTAssertEqual(error, .noInternet)
        }
    }

    private func makeClient() -> NetworkClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return NetworkClient(session: URLSession(configuration: configuration))
    }

    private func makeRequest() throws -> URLRequest {
        URLRequest(url: try XCTUnwrap(URL(string: "https://example.test/resource")))
    }
}
