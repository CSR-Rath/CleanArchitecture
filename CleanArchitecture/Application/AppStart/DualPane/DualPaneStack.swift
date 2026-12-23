//
//  DualPaneStack.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/23/26.
//


import SwiftUI

/// Root on the left and the navigation stack on the right when there is room,
/// otherwise a normal single NavigationStack.
struct DualPaneStack<Route: Hashable, Root: View, Placeholder: View, Destination: View>: View {
    @Binding var path: [Route]
    var isEnabled = true
    var minPaneWidth: CGFloat = 320
    var onLayoutChange: (Bool) -> Void = { _ in }
    var onStateChange: (DuoScreenState) -> Void = { _ in }
    
    @ViewBuilder let rootView: () -> Root
    @ViewBuilder let placeholderView: () -> Placeholder
    @ViewBuilder let destinationView: (Route) -> Destination
    
  
    var body: some View {
        GeometryReader { proxy in
            let state = DuoDetector.state(for: proxy.size)
            let isDual = isEnabled
                && state == .isLandScape
                && proxy.size.width >= minPaneWidth * 2

            HStack(spacing: 0) {
                
                
                if isDual {
                    // Put the divider at the middle of the physical screen,
                    // even when the side safe areas are different.
                    let insets = proxy.safeAreaInsets
                    let fullWidth = proxy.size.width + insets.leading + insets.trailing

                    NavigationStack { rootView() }
                        .frame(width: fullWidth / 2 - insets.leading)
                }


                // This stack stays in the hierarchy in both layouts,
                // so the path survives rotation.
                NavigationStack(path: $path) {
                    Group {
                        if isDual {
                            placeholderView()
                        } else {
                            rootView()
                        }
                    }
                    .navigationDestination(for: Route.self) { destinationView($0) }
                }
            }
            .onAppear {
                onLayoutChange(isDual)
                onStateChange(state)
            }
            .onChange(of: state) { onStateChange($0) }
            .onChange(of: isDual) { onLayoutChange($0) }
        }
    }
}
