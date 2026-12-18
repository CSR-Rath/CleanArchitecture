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
    
    init() {
        _profileVM = StateObject(
            wrappedValue: ProfileDIContainer().makeProfileViewModel()
        )
        _homeVM = StateObject(
            wrappedValue: HomeDIContainer().makeHomeViewModel()
        )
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
        }
    }
}
