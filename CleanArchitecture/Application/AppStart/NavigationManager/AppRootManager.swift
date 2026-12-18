//
//  AppRootManager.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/26/26.
//

import SwiftUI
import Combine

@MainActor
final class AppRootManager: ObservableObject {
    
    static let shared = AppRootManager()
    
    private let rootKey = "app_root"

    @Published private(set) var root: AppRoot

   private init() {
//        if ProcessInfo.processInfo.arguments.contains("-UI_TESTING") {
//            root = .main
//            return
//        }
//
//        let savedRoot = UserDefaults.standard.string(forKey: rootKey)
//        root = savedRoot.flatMap(AppRoot.init(rawValue:)) ?? .splash
       root = .main
    }

    func setRoot(_ newRoot: AppRoot) {
        guard root != newRoot else { return }

        withAnimation(.easeInOut) {
            root = newRoot
        }

        UserDefaults.standard.set(newRoot.rawValue, forKey: rootKey)
    }
}


enum AppRoot: String {
    case splash
    case login
    case main
}
