//
//  Extension + windowOverlay.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/26/26.
//

import SwiftUI

private struct WindowOverlayModifier<Overlay: View>: ViewModifier {
    @Binding var isPresented: Bool
    @ViewBuilder let overlay: () -> Overlay
    
    @State private var hostingController: UIHostingController<Overlay>?
    
    func body(content: Content) -> some View {
        content
            .onAppear {
                if isPresented {
                    updateOverlay(show: true)
                }
            }
            .onChange(of: isPresented) { show in
                updateOverlay(show: show)
            }
            .onDisappear {
                removeOverlay(animated: false)
            }
    }
    
    private func updateOverlay(show: Bool) {
        if show {
            if let existing = hostingController {
                existing.rootView = overlay()
                return
            }
            guard let window = getKeyWindow() else { return }
            
            let controller = UIHostingController(rootView: overlay())
            controller.view.backgroundColor = .clear
            controller.view.frame = window.bounds
            controller.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            controller.view.alpha = 0
            
            window.addSubview(controller.view)
            self.hostingController = controller
            
            UIView.animate(withDuration: 0.2) {
                controller.view.alpha = 1
            }
        } else {
            removeOverlay(animated: true)
        }
    }
    
    private func removeOverlay(animated: Bool) {
        guard let controller = hostingController else { return }
        // Clear reference immediately so rapid re-triggers aren't blocked
        self.hostingController = nil
        
        if animated {
            UIView.animate(withDuration: 0.2) {
                controller.view.alpha = 0
            } completion: { _ in
                controller.view.removeFromSuperview()
            }
        } else {
            controller.view.removeFromSuperview()
        }
    }
    
    private func getKeyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }?
            .windows
            .first { $0.isKeyWindow }
    }
}

extension View {
    func windowOverlay<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        modifier(WindowOverlayModifier(isPresented: isPresented, overlay: content))
    }
}
