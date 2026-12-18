//
//  FeedItemDTO.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation

struct FeedItemDTO: Decodable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}
