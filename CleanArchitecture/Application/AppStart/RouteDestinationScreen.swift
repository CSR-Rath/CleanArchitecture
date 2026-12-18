//
//  AppCoordinatorView.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/26/26.
//

import SwiftUI

@MainActor
struct RouteDestinationScreen: View {
    
    @StateObject private var appRootManager = AppRootManager.shared
    @StateObject private var navigationManager = NavigationManager.shared
    @AppStorage("appearance.darkMode") private var isDarkModeEnabled = false
    private let appDIContainer: AppDIContainer

    init(appDIContainer: AppDIContainer) {
        self.appDIContainer = appDIContainer
    }
    

    var body: some View {
        Group {
            switch appRootManager.root {
            case .splash:
                splashView

            case .login:
                loginView

            case .main:
                TabViewScreen(appDIContainer: appDIContainer)
            }
        }
        .animation(.easeInOut, value: appRootManager.root)
        .preferredColorScheme(isDarkModeEnabled ? .dark : nil)
    }

    private var splashView: some View {
        VStack(spacing: 20) {
            Image(systemName: "building.columns.fill")
                .font(.system(size: 55))
                .foregroundStyle(.blue)

            Text("Banking App Demo")
                .font(.largeTitle.bold())

            Button("Get Started") {
                appRootManager.setRoot(.login)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var loginView: some View {
        VStack(spacing: 20) {
            Text("Login")
                .font(.largeTitle.bold())

            Text("Authentication is not connected. Continue in demo mode.")
                .multilineTextAlignment(.center)

            Button("Continue in demo mode") {
                navigationManager.popToRoot()
                appRootManager.setRoot(.main)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    private var mainView: some View {
        NavigationStack(path: $navigationManager.path) {
            VStack(spacing: 16) {
                Text("Home Screen")
                    .font(.largeTitle.bold())

                Button("Open Profile") {
                    navigationManager.push(.profile(userID: 123))
                }

                Button("Open Feed and Profile") {
                    navigationManager.push(.tabBar)
                }
                .accessibilityIdentifier("open_feed_and_profile")

                Button("Open Orders") {
                    navigationManager.push(.orders)
                }
                .accessibilityIdentifier("open_orders")

                Button("Open Settings") {
                    navigationManager.push(.settings)
                }
                .accessibilityIdentifier("open_settings")

                Button("Open Detail") {
                    navigationManager.push(.detail(id: 1001))
                }
                .accessibilityIdentifier("open_detail")

                Button("Open Transfer Demo") {
                    navigationManager.push(.transferDemo)
                }
                .accessibilityIdentifier("open_transfer_demo")

                Divider()

                Button("Logout") {
                    navigationManager.popToRoot()
                    appRootManager.setRoot(.login)
                }
                .foregroundStyle(.red)
            }
            .buttonStyle(.bordered)
            .navigationTitle("Home")
            .navigationDestination(for: AppRouteScreen.self) { route in
                destination(for: route)
            }
        }
    }

    @ViewBuilder
    private func destination(for route: AppRouteScreen) -> some View {
        switch route {
        case .detail(let id):
            DetailView(title: "Detail \(id)", navigation: navigationManager)

        case .profile(let userID):
            ProfileScreen(
                viewModel: appDIContainer.makeProfileViewModel(),
                userID: userID
            )

        case .orders:
            OrdersScreen()

        case .settings:
            SettingsScreen()

        case .tabBar:
            TabViewScreen(appDIContainer: appDIContainer)

        case .transferDemo:
            TransferScreen()
        }
    }
}

// MARK: - Reusable Feature Screen

struct DetailView: View {
    let title: String
    @ObservedObject var navigation: NavigationManager

    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.largeTitle.bold())

            Button("Push TabBar") {
                navigation.push(.tabBar)
            }
            .buttonStyle(.borderedProminent)

            Button("Pop One Screen") {
                navigation.pop()
            }
            .buttonStyle(.bordered)

            Button("Pop To Root") {
                navigation.popToRoot()
            }
            .buttonStyle(.bordered)

            Button("Pop Two Screens") {
                navigation.pop(2)
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
