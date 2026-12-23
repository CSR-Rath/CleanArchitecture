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
        DualPaneStack(
            path: $navigation.path,
            isEnabled: appRootManager.root != .splash,
            onLayoutChange: { navigation.isDualPane = $0 },
            onStateChange: { navigation.duoState = $0 },
            rootView :{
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
        },placeholderView:{
            ZStack {
                Color.orange.ignoresSafeArea()
                switch appRootManager.root {
                case .login:
                    Text("Select an item: login")
                        .foregroundStyle(.secondary)
                case .tabbar:
                    Text("Select an item: tabbar")
                case .splash:
                    Text("Select an item: splash")
                }
            }
        },destinationView: { route in
            destination(for: route)
        })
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
        ScrollView {
            VStack(spacing: 16) {
                Text("Duo state: \(String(describing: navigation.duoState))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                Button("Open Profile") { navigation.open(.profile(userID: 123)) }
                Button("Open Orders") { navigation.open(.orders) }
                    .accessibilityIdentifier("open_orders")
                Button("Open Settings") { navigation.open(.settings) }
                    .accessibilityIdentifier("open_settings")
                Button("Open Detail") { navigation.open(.detail(id: 1001)) }
                    .accessibilityIdentifier("open_detail")
                Button("Open Transfer Demo") { navigation.open(.transferDemo) }
                    .accessibilityIdentifier("open_transfer_demo")
                Button("Open Accounts") { navigation.open(.accounts) }
                    .accessibilityIdentifier("open_accounts")
                Button("Open Cards") { navigation.open(.cards) }
                    .accessibilityIdentifier("open_cards")
                Button("Open Notifications") { navigation.open(.notifications) }
                    .accessibilityIdentifier("open_notifications")

                Divider()

                Button("Logout") { appRootManager.setRoot(.login) }
                    .foregroundStyle(.red)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .buttonStyle(.bordered)
        .navigationTitle("Home")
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

        case .accounts:
            AccountsDemoScreen()

        case .accountDetail(let name):
            AccountDetailDemoScreen(name: name)

        case .cards:
            CardsDemoScreen()

        case .notifications:
            NotificationsDemoScreen()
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
