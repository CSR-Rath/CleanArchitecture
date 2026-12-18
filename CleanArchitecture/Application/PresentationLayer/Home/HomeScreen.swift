//
//  HomeScreen.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 9/18/26.
//

import SwiftUI

struct HomeScreen: View {
    @ObservedObject private var viewModel: HomeViewModel
    
    init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack {
            
            Text("content")
            
            if viewModel.isLoading {
                ProgressView("Loading Feed...")
                    .background(Color.red)
                // .accessibilityIdentifier(AccessibilityID.Home.loadingView)
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Text("Error: \(error)")
                    // .accessibilityIdentifier(AccessibilityID.Home.errorText)
                        .foregroundColor(.red)
                    Button("Retry") {
                        Task { await viewModel.loadFeed() }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                
                List(viewModel.items) { item in
                    VStack(alignment: .leading, spacing: 6) {
                        
                        Text("\(1). \(item.title)")
                            .font(.headline)
                        
                        Text(item.body)
                            .font(.subheadline)
                            .foregroundStyle(.orange)
                    }
                    
                    
                }
                
            }
        }
        .onAppear(){
            Task{
                await viewModel.loadFeed()
            }
        }
    }
}
