//
//  AppRouteScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/26/26.
//

import Foundation

enum AppRouteScreen: Hashable {
    case detail(id: Int)
    case profile(userID: Int)
    case orders
    case settings
    case transferDemo
    case accounts
    case accountDetail(name: String)
    case cards
    case notifications
}
