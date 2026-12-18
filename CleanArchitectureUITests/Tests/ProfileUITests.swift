//
//  ProfileUITests.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/19/26.
//


import XCTest

final class ProfileUITests: BaseUITestCase {

    func testProfileDetailsDisplaySuccessfully() {
        let profilePage = ProfilePageObject(app: app)
        profilePage.openProfile()

        XCTAssertTrue(
            profilePage.waitForProfileToLoad(timeout: 10),
            "Expected profile details list to appear within 10 seconds"
        )

        XCTAssertTrue(
            profilePage.nameLabel.exists,
            "Expected profile name label to be visible"
        )
        
        XCTAssertTrue(
            profilePage.emailLabel.exists,
            "Expected profile email label to be visible"
        )
    }
}
