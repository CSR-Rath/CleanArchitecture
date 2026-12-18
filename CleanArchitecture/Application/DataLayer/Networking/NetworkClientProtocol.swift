//
//  NetworkClientProtocol.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/27/26.
//

import Foundation

protocol NetworkClientProtocol: Sendable {
    func request<T: Decodable>(_ urlRequest: URLRequest) async throws -> T
}
