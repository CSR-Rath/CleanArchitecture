//
//  HomeUITests.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import XCTest

final class HomeUITests: BaseUITestCase {

    func testFeedDisplaysSuccessfully() {
        let homePage = HomePageObject(app: app)

        homePage.openFeed()

        XCTAssertTrue(
            homePage.waitForFeedToLoad(timeout: 10),
            "Expected feed list to appear within 10 seconds"
        )

        XCTAssertTrue(
            homePage.postTitle(id: 1).waitForExistence(timeout: 10),
            "Expected post title with ID 1 to be visible"
        )
    }
}
