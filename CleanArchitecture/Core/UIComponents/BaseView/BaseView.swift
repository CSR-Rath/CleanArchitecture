//
//  BaseView.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

struct BaseView<Content: View>: View {
    
    private let title: String
    private let showBack: Bool
    private let titleDisplayMode: NavigationBarItem.TitleDisplayMode
    private let loadingAccessibilityIdentifier: String
    @Binding private var state: UIState
    @ViewBuilder private let contentView: () -> Content
    
    @State private var alertData: AlertData?
    
    init(
        fileID: String = #fileID,
        title: String = "",
        showBack: Bool = true,
        titleDisplayMode: NavigationBarItem.TitleDisplayMode = .large,
        state: Binding<UIState> = .constant(.idle),
        loadingAccessibilityIdentifier: String = "base_loading_view",
        @ViewBuilder content: @escaping () -> Content,
       
    ) {
        self.title = title
        self.showBack = showBack
        self.titleDisplayMode = titleDisplayMode
        self.loadingAccessibilityIdentifier = loadingAccessibilityIdentifier
        self._state = state
        self.contentView = content
        
        debugLog( "===> FileName:\(fileID)")
    }
    
    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()
            
            contentView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .windowOverlay(isPresented: isLoading) {
            loadingView
        }
        .onChange(of: state) { newState in
            stateAlertView(from: newState)
        }
        .alert(item: $alertData) { alert in
            alertItemView(alert: alert)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(titleDisplayMode)
        .navigationBarBackButtonHidden(true)
        .toolbarBack(showBack: showBack)
    }
}

// MARK: Alert action view
private extension BaseView {
    
    func alertItemView(alert: AlertData) -> Alert{
        if let leftBtn = alert.leftBtn {
            return Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                primaryButton: .default(
                    Text(alert.rightBtn?.title ?? ""),
                    action: alert.rightBtn?.action
                ),
                secondaryButton: .cancel(
                    Text(leftBtn.title),
                    action: leftBtn.action
                )
            )
        } else {
            return Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(
                    Text(alert.rightBtn?.title ?? ""),
                    action: alert.rightBtn?.action
                )
            )
        }
    }
    
}


// MARK: - Loading view
private extension BaseView{
    
    var loadingView: some View{
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            ProgressView()
                .accessibilityIdentifier(loadingAccessibilityIdentifier)
                .padding(20)
                .background(Color(UIColor.systemBackground))
                .cornerRadius(10)
                .shadow(radius: 5)
        }
    }
}



// MARK: - UIState Handling & Alerts
private extension BaseView {
    
    var isLoading: Binding<Bool> {
        Binding(
            get: { state.isLoadingOverlay },
            set: { _ in }
        )
    }
    
    func stateAlertView(from state: UIState) {
        switch state {
        case .info(let message, let leftBtn, let rightBtn):
            alertData = AlertData(
                title: "Notice",
                message: message,
                leftBtn: leftBtn.map { button in
                    ButtonInfo(
                        title: button.title,
                        action: {
                            clearAlert()
                            button.action?()
                        }
                    )
                },
                rightBtn: ButtonInfo(
                    title: rightBtn.title,
                    action: {
                        clearAlert()
                        rightBtn.action?()
                    }
                )
            )
            
        case .failed(let message):
            alertData = AlertData(
                title: "Error",
                message: message,
                leftBtn: nil,
                rightBtn: ButtonInfo(
                    title: "OK",
                    action: {
                        clearAlert()
                    }
                )
            )
            
        case .failedAction(let message, let leftBtn, let rightBtn):
            alertData = AlertData(
                title: "Action Required",
                message: message,
                leftBtn: leftBtn.map { button in
                    ButtonInfo(
                        title: button.title,
                        action: {
                            clearAlert()
                            button.action?()
                        }
                    )
                },
                rightBtn: ButtonInfo(
                    title: rightBtn.title,
                    action: {
                        clearAlert()
                        rightBtn.action?()
                    }
                )
            )
            
        default:
            alertData = nil
        }
    }
    
    func clearAlert() {
        alertData = nil
        state = .idle
    }
}

// MARK: - Alert Model
private struct AlertData: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let leftBtn: ButtonInfo?
    let rightBtn: ButtonInfo?
}
