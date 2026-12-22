//
//  TopViewScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/21/26.
//

final class TopScreen {
    static let shared = TopScreen()
    private init() {}
    var isTopScreen: TopView = .none
}


enum TopView{
    case homeScreen
    case none
}
