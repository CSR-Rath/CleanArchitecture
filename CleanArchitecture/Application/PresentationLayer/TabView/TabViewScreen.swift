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

//            #if DEBUG
//
//            BaseViewDemoScreen()
//                .tabItem {
//                    Label("BaseView", systemImage: "rectangle.stack")
//                }
//                .tag(4)
//
//            #endif
        }
        .navigationTitle("Profile")
//        .toolbar {
////            Button( AppRootManager.shared.setRoot(.login)) {
////                Text("Hello")
////            }
////            Button("Hello") {
////                AppRootManager.shared.setRoot(.login)
////            }
//            
////            Button {
////                AppRootManager.shared.setRoot(.login)
////            }
//        }
    }
}
