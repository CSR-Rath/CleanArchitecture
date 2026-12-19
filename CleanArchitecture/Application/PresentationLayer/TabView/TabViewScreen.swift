//
//  TabViewScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/7/26.
//

import SwiftUI

@MainActor
struct TabViewScreen: View {
    
    @StateObject private var profileVM: ProfileViewModel
    @StateObject private var homeVM: HomeViewModel
    @StateObject private var todosVM: TodosViewModel
    
    init(appDIContainer: AppDIContainer) {
        let viewModels = appDIContainer.makeTabViewModels()
        _profileVM = StateObject(wrappedValue: viewModels.profile)
        _homeVM = StateObject(wrappedValue: viewModels.home)
        _todosVM = StateObject(wrappedValue: viewModels.todos)
    }
    
    var body: some View {
        
        TabView {
            ProfileScreen(viewModel: profileVM)
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
                .tag(0)
            
            HomeScreen(viewModel: homeVM)
                .tabItem {
                    Label("Feed", systemImage: "house")
                }
                .tag(1)

            TodosScreen(viewModel: todosVM)
                .tabItem {
                    Label("Todos", systemImage: "checklist")
                }
                .tag(2)

            #if DEBUG
            DualSIMScreen()
                .tabItem {
                    Label("Dual SIM", systemImage: "simcard.2")
                }
                .tag(3)

            BaseViewDemoScreen()
                .tabItem {
                    Label("BaseView", systemImage: "rectangle.stack")
                }
                .tag(4)

            ActivationDuoScreen(onContinue: {}, onBack: {})
                .tabItem {
                    Label("Duo Demo", systemImage: "rectangle.split.2x1")
                }
                .tag(5)
            #endif
        }
    }
}
