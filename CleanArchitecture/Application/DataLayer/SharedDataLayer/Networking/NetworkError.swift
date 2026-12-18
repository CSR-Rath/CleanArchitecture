//
//  NetworkError.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation

enum NetworkError: Error, Equatable {
    case noInternet
    case timeout
    case invalidURL
    case invalidResponse
    case invalidRequestBody
    case httpError(statusCode: Int, data: Data? = nil)
    case decodingError(detail: String? = nil)
    case unknown(message: String)
}

// MARK: - LocalizedError (User-Facing Messages)

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .noInternet:
            return "No internet connection. Please check your network."
        case .timeout:
            return "The connection timed out. Please try again."
        case .invalidURL:
            return "Invalid request URL."
        case .invalidResponse:
            return "Invalid response from server."
        case .invalidRequestBody:
            return "Failed to construct or encode the request body."
        case .httpError(let statusCode, _):
            return Self.message(forHTTPStatus: statusCode)
        case .decodingError:
            return "Failed to process data from server."
        case .unknown(let message):
            return message
        }
    }

    private static func message(forHTTPStatus statusCode: Int) -> String {
        switch statusCode {
        case 400: return "Bad Request (400). Please check your input."
        case 401: return "Session expired (401). Please log in again."
        case 403: return "You do not have permission to perform this action (403)."
        case 404: return "Requested resource not found (404)."
        case 422: return "Validation failed (422). Please check your input."
        case 429: return "Too many requests (429). Please slow down and try again."
        case 500...599: return "Server error (\(statusCode)). Please try again later."
        default: return "HTTP Error: Status code \(statusCode)."
        }
    }
}

// MARK: - Error Mapping & Helpers

extension NetworkError {
    /// Converts raw `URLError`, `DecodingError`, or generic errors into a typed `NetworkError`.
    static func map(_ error: Error) -> NetworkError {
        if let networkError = error as? NetworkError {
            return networkError
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed:
                return .noInternet
            case .timedOut:
                return .timeout
            case .badURL, .unsupportedURL:
                return .invalidURL
            default:
                return .unknown(message: urlError.localizedDescription)
            }
        }

        if let decodingError = error as? DecodingError {
            return .decodingError(detail: String(describing: decodingError))
        }

        return .unknown(message: error.localizedDescription)
    }

    /// Decodes a custom error payload returned by your backend on 4xx/5xx responses.
    func decodeErrorBody<T: Decodable>(as type: T.Type, decoder: JSONDecoder = JSONDecoder()) -> T? {
        guard case .httpError(_, let data?) = self else { return nil }
        return try? decoder.decode(T.self, from: data)
    }
}

// MARK: - Convenient User Message Property

extension Error {
    /// A user-facing message for any error in the UI layer.
    var userMessage: String {
        NetworkError.map(self).errorDescription ?? localizedDescription
    }
}
