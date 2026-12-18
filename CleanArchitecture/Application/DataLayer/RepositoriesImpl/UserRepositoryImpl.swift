//
//  UserRepositoryImpl.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation

final class UserRepositoryImpl: UserRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
    }

    func getUser(id: Int) async throws -> User {
        let request = try BuildRequest.makeRequest(path: .users(id: "\(id)"))
        let dto: UserDTO = try await networkClient.request(request)

        guard let user = UserMapper.mapToDomain(dto) else {
            throw NetworkError.decodingError(detail: "Failed to map UserDTO to User")
        }
        return user
    }
}
