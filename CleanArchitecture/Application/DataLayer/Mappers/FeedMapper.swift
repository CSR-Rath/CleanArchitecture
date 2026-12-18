//
//  FeedMapper.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation

enum FeedMapper {
    static func mapToDomain(_ dto: FeedItemDTO) -> FeedItem {
        return FeedItem(
            id: dto.id,
            userId: dto.userId,
            title: dto.title,
            body: dto.body
        )
    }
}
