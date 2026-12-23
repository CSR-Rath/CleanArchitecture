//
//  Navigation.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/21/26.
//

import SwiftUI
import Combine

@MainActor
final class AppNavigation: ObservableObject {
    
    static let shared = AppNavigation()
    
    private init() {}
    
    // Use [AppRouteScreen] instead of NavigationPath to allow route inspection
    @Published var path: [AppRouteScreen] = []
    @Published var isDualPane = false
    @Published var duoState: DuoScreenState = .notSupported

    /// For the root screen's buttons: in dual pane, replace the right side.
    func open(_ route: AppRouteScreen) {
        if isDualPane { path = [route] } else { path.append(route) }
    }

    func push(_ route: AppRouteScreen) {
        path.append(route)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func pop(_ count: Int) {
        guard count > 0, !path.isEmpty else { return }
        path.removeLast(min(count, path.count))
    }

    func popToRoot(animated: Bool = true) {
        guard !path.isEmpty else { return }

        var transaction = Transaction()
        transaction.disablesAnimations = !animated

        withTransaction(transaction) {
            path.removeAll()
        }
    }
    
    
    func popToRootTransaction() {
        guard !path.isEmpty else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            path.removeAll()
        }
    }
    

    /// Pops back until the specified route becomes the top screen.
    func popTo(_ route: AppRouteScreen) {
        // Find the last occurrence of the target screen in the stack
        guard let index = path.lastIndex(of: route) else { return }
        // Keep everything up to and including that route
        path = Array(path.prefix(through: index))
    }

    /// Pops back so that the specified route itself is removed, landing on whatever preceded it.
    func popBefore(_ route: AppRouteScreen) {
        guard let index = path.lastIndex(of: route) else { return }
        path = Array(path.prefix(upTo: index))
    }

    func replaceCurrent(with route: AppRouteScreen) {
        guard !path.isEmpty else {
            path.append(route)
            return
        }
        path.removeLast()
        path.append(route)
    }
}
