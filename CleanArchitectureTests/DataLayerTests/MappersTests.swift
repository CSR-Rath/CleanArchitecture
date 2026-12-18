//
//  MappersTests.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import XCTest
@testable import CleanArchitecture

final class MappersTests: XCTestCase {
    func testFeedMapperWithValidDTO() {
        let dto = FeedItemDTO(id: 1, userId: 1, title: "Title", body: "Body")
        let entity = FeedMapper.mapToDomain(dto)

        XCTAssertEqual(entity.id, 1)
        XCTAssertEqual(entity.userId, 1)
        XCTAssertEqual(entity.title, "Title")
        XCTAssertEqual(entity.body, "Body")
    }

    func testFeedDTORejectsMissingRequiredFields() {
        let json = Data(#"{"id":1,"userId":1,"title":"Title"}"#.utf8)

        XCTAssertThrowsError(try JSONDecoder().decode(FeedItemDTO.self, from: json))
    }

    func testUserMapperWithValidDTO() {
        let dto = UserDTO(id: 1, name: "Test User", email: "test@example.com")
        let entity = UserMapper.mapToDomain(dto)

        XCTAssertEqual(entity.id, 1)
        XCTAssertEqual(entity.name, "Test User")
        XCTAssertEqual(entity.email, "test@example.com")
    }

    func testUserDTORejectsMissingRequiredFields() {
        let json = Data(#"{"id":1,"name":"Test User"}"#.utf8)

        XCTAssertThrowsError(try JSONDecoder().decode(UserDTO.self, from: json))
    }
}
