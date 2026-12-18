//
//  NetworkClientProtocol.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation

struct EmptyResponse: Decodable, Equatable {}

protocol NetworkClientProtocol: Sendable {
    func request<T: Decodable>(_ urlRequest: URLRequest) async throws -> T
}

final class NetworkClient: NetworkClientProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder

    init(
        session: URLSession = NetworkClient.makeDefaultSession(),
        decoder: JSONDecoder = NetworkClient.makeDefaultDecoder()
    ) {
        self.session = session
        self.decoder = decoder
    }

    func request<T: Decodable>(_ urlRequest: URLRequest) async throws -> T {
        LoggingAPIManager.logRequest(urlRequest)

        do {
            let (data, response) = try await session.data(for: urlRequest)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }

            LoggingAPIManager.logResponse(httpResponse, data: data)

            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.httpError(statusCode: httpResponse.statusCode, data: data)
            }

            if T.self == EmptyResponse.self, data.isEmpty, let empty = EmptyResponse() as? T {
                return empty
            }

            return try decoder.decode(T.self, from: data)
        } catch {
            LoggingAPIManager.logError(error, for: urlRequest)
            throw NetworkError.map(error)
        }
    }

    // MARK: - Default Configurations

    static func makeDefaultSession(timeout: TimeInterval = 15) -> URLSession {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = timeout
        config.timeoutIntervalForResource = timeout * 2
        return URLSession(configuration: config)
    }

    static func makeDefaultDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }
}
