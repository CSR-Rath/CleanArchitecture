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
    @StateObject private var navigation = AppNavigation.shared
    @AppStorage("appearance.darkMode") private var isDarkModeEnabled = false
    private let appDIContainer: AppDIContainer

    init(appDIContainer: AppDIContainer) {
        self.appDIContainer = appDIContainer
    }
    

    var body: some View {
        NavigationStack(path: $navigation.path) {
            Group {
                switch appRootManager.root {
                case .splash:
                    splashView
                case .login:
                    loginView
                case .tabbar:
                    TabViewScreen(appDIContainer: appDIContainer)
                }
            }
            .navigationDestination(for: AppRouteScreen.self) { route in  // inside the stack
                destination(for: route)
            }
        }
        .environmentObject(AppRootManager.shared)
        .environmentObject(AppNavigation.shared)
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
        mainView
    }

    private var mainView: some View {
//        NavigationStack(path: $navigation.path) {
            VStack(spacing: 16) {
                Text("Home Screen")
                    .font(.largeTitle.bold())

                Button("Open Profile") {
                    navigation.push(.profile(userID: 123))
                }


                Button("Open Orders") {
                    navigation.push(.orders)
                }
                .accessibilityIdentifier("open_orders")

                Button("Open Settings") {
                    navigation.push(.settings)
                }
                .accessibilityIdentifier("open_settings")

                Button("Open Detail") {
                    navigation.push(.detail(id: 1001))
                }
                .accessibilityIdentifier("open_detail")

                Button("Open Transfer Demo") {
                    navigation.push(.transferDemo)
                }
                .accessibilityIdentifier("open_transfer_demo")

                Divider()

                Button("Logout") {
                    appRootManager.setRoot(.login)
                }
                .foregroundStyle(.red)
            }
            .buttonStyle(.bordered)
            .navigationTitle("Home")
       
//        }
    }

    @ViewBuilder
    private func destination(for route: AppRouteScreen) -> some View {
        switch route {
        case .detail(let id):
            DetailView(title: "Detail \(id)")

        case .profile(let userID):
            ProfileScreen(
                viewModel: appDIContainer.makeProfileViewModel(),
                userID: userID
            )

        case .orders:
            OrdersScreen()

        case .settings:
            SettingsScreen()

        case .transferDemo:
            TransferScreen()
        }
    }
}

// MARK: - Reusable Feature Screen

struct DetailView: View {
    let title: String
    @EnvironmentObject var navigation: AppNavigation

    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.largeTitle.bold())

            Button("Push TabBar") {
                AppRootManager.shared.setRoot(.tabbar)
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

            Button("Logout", role: .destructive) {
                AppRootManager.shared.setRoot(.login)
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
