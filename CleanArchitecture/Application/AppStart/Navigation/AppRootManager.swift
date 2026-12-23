//
//  AppRootManager.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/26/26.
//

import SwiftUI
import Combine

enum AppRootScreen: String {
    case splash
    case login
    case tabbar
}

@MainActor
final class AppRootManager: ObservableObject {
    
    static let shared = AppRootManager()
    
    private let rootKey = "app_root"

    @Published private(set) var root: AppRootScreen

   private init() {
//        if ProcessInfo.processInfo.arguments.contains("-UI_TESTING") {
//            root = .tabbar
//            return
//        }

        let savedRoot = UserDefaults.standard.string(forKey: rootKey)
        root = savedRoot.flatMap(AppRootScreen.init(rawValue:)) ?? .splash
    }

    func setRoot(_ newRoot: AppRootScreen) {
        guard root != newRoot else { return }

        var transaction = Transaction()
        transaction.disablesAnimations = true

        withTransaction(transaction) {
            root = newRoot
            AppNavigation.shared.path.removeAll()
        }

        UserDefaults.standard.set(newRoot.rawValue, forKey: rootKey)
    }
}
