//
//  FeedRepositoryImpl.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation

final class FeedRepositoryImpl: FeedRepositoryProtocol {
    private let networkClient: NetworkClientProtocol

    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
    }

    func getFeed() async throws -> [FeedItem] {
        let request = try BuildRequest.makeRequest(path: .posts)
        let dtos: [FeedItemDTO] = try await networkClient.request(request)
        return dtos.compactMap(FeedMapper.mapToDomain)
    }
}
