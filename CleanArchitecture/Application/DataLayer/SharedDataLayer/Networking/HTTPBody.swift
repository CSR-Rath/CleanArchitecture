//
//  HTTPBody.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation


enum HTTPBody {
    case parameters(Parameters)
    case encodable(any Encodable, encoder: JSONEncoder = HTTPBody.defaultEncoder)

    static var defaultEncoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }

    func encode() throws -> (data: Data, contentType: String) {
        switch self {
        case .parameters(let params):
            guard JSONSerialization.isValidJSONObject(params) else {
                throw NetworkError.invalidRequestBody
            }
            let data = try JSONSerialization.data(withJSONObject: params, options: [])
            return (data, "application/json; charset=UTF-8")

        case .encodable(let encodable, let encoder):
            let data = try encoder.encode(AnyEncodable(encodable))
            return (data, "application/json; charset=UTF-8")
        }
    }
}

private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ encodable: any Encodable) {
        self._encode = encodable.encode
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
