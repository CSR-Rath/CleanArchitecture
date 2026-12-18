//
//  LoggingAPIManager.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation
import os

// MARK: - Logging Helpers

enum LoggingAPIManager {
    private static let logger = Logger(
        subsystem: Bundle.main.bundleIdentifier ?? "com.cleanarchitecture.app",
        category: "API"
    )

    static func logRequest(_ request: URLRequest) {
        #if DEBUG
        let method = request.httpMethod ?? "UNKNOWN"
        let url = request.url?.absoluteString ?? "Invalid URL"

        var lines: [String] = ["🚀 [REQUEST] \(method) -> \(url)"]

        if let headers = request.allHTTPHeaderFields, !headers.isEmpty {
            lines.append("   Headers: \(sanitizeHeaders(headers))")
        }

        if let body = request.httpBody, !body.isEmpty, let formattedBody = prettyPrintJSON(body) {
            lines.append("   Body:\n\(formattedBody)")
        }

        logger.debug("\(lines.joined(separator: "\n"), privacy: .public)")
        #endif
    }

    static func logResponse(_ response: URLResponse?, data: Data?) {
        #if DEBUG
        guard let httpResponse = response as? HTTPURLResponse else {
            logger.error("⚠️ [RESPONSE] Invalid or non-HTTP response")
            return
        }

        let statusCode = httpResponse.statusCode
        let url = httpResponse.url?.absoluteString ?? "Invalid URL"
        let symbol = (200...299).contains(statusCode) ? "📥" : "⚠️"

        var lines: [String] = ["\(symbol) [RESPONSE \(statusCode)] <- \(url)"]

        if let headers = httpResponse.allHeaderFields as? [String: String], !headers.isEmpty {
            lines.append("   Headers: \(sanitizeHeaders(headers))")
        }

        if let data, !data.isEmpty, let formattedJSON = prettyPrintJSON(data) {
            lines.append("   Response Body:\n\(formattedJSON)")
        } else {
            lines.append("   Response Body: <empty>")
        }

        if (200...299).contains(statusCode) {
            logger.debug("\(lines.joined(separator: "\n"), privacy: .public)")
        } else {
            logger.error("\(lines.joined(separator: "\n"), privacy: .public)")
        }
        #endif
    }

    static func logError(_ error: Error, for request: URLRequest? = nil) {
        #if DEBUG
        let method = request?.httpMethod ?? ""
        let url = request?.url?.absoluteString ?? ""
        let target = [method, url].filter { !$0.isEmpty }.joined(separator: " ")

        var lines: [String] = ["❌ [ERROR] \(target.isEmpty ? "" : "\(target) -> ")\(error.localizedDescription)"]

        if let decodingError = error as? DecodingError {
            lines.append("   Decoding Detail: \(describeDecodingError(decodingError))")
        }

        logger.error("\(lines.joined(separator: "\n"), privacy: .public)")
        #endif
    }

    // MARK: - Private Helpers

    private static func prettyPrintJSON(_ data: Data) -> String? {
        guard
            let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []),
            let prettyData = try? JSONSerialization.data(withJSONObject: jsonObject, options: [.prettyPrinted, .sortedKeys]),
            let prettyString = String(data: prettyData, encoding: .utf8)
        else {
            return String(data: data, encoding: .utf8) ?? "<Binary Data: \(data.count) bytes>"
        }
        return prettyString
    }

    /// Redacts sensitive headers to avoid leaking credentials in debug logs.
    private static func sanitizeHeaders(_ headers: [String: String]) -> [String: String] {
        let sensitiveKeys: Set<String> = [
            "authorization",
            "token",
            "x-api-key",
            "api-key",
            "cookie",
            "set-cookie"
        ]

        var sanitized = headers
        for key in headers.keys where sensitiveKeys.contains(key.lowercased()) {
            sanitized[key] = "[REDACTED]"
        }
        return sanitized
    }

    private static func describeDecodingError(_ error: DecodingError) -> String {
        switch error {
        case .keyNotFound(let key, let context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Missing key '\(key.stringValue)' at path '\(path)'"
        case .typeMismatch(let type, let context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Type mismatch for '\(type)' at path '\(path)' — \(context.debugDescription)"
        case .valueNotFound(let type, let context):
            let path = context.codingPath.map(\.stringValue).joined(separator: ".")
            return "Null/missing value for '\(type)' at path '\(path)'"
        case .dataCorrupted(let context):
            return "Corrupted data — \(context.debugDescription)"
        @unknown default:
            return error.localizedDescription
        }
    }
}
