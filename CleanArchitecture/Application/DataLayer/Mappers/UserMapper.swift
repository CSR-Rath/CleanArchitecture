//
//  UserMapper.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import Foundation

enum UserMapper {
    static func mapToDomain(_ dto: UserDTO) -> User {
        return User(
            id: dto.id,
            name: dto.name,
            email: dto.email
        )
    }
}
