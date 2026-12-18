//
//  RequestBuilder.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation

struct RequestBuilder {

    private static let baseURL = "https://jsonplaceholder.typicode.com"

    static func makeRequest(
        path: APIEndpoint,
        method: HTTPMethod = .get,
        query: QueryParameters? = nil,
        headers: HTTPHeaders? = nil,
        token: String? = nil,
        body: HTTPBody? = nil
    ) throws -> URLRequest {

        let normalizedPath = path.path.hasPrefix("/") ? path.path : "/\(path.path)"

        guard var components = URLComponents(string: baseURL + normalizedPath) else {
            throw NetworkError.invalidURL
        }

        if let query, !query.isEmpty {
            components.queryItems = query.map {
                URLQueryItem(name: $0.key, value: $0.value)
            }
        }

        guard let url = components.url else {
            throw NetworkError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        if let token, !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        headers?.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }

        if let body {
            let (data, contentType) = try body.encode()
            request.httpBody = data
            request.setValue(contentType, forHTTPHeaderField: "Content-Type")
        }

        return request
    }
}
