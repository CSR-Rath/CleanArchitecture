//
//  BaseView.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

// MARK: - Handle icons
enum IconBar{
    case back
    case close
    case none
}

// MARK: - Alert Model
private struct AlertData: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let leftBtn: ButtonInfo?
    let rightBtn: ButtonInfo?
}


struct BaseView<Content: View>: View {
    
    @Environment(\.dismiss) private var dismiss
    
    private let iconBar: IconBar
    private let title: String
    private let titleDisplayMode: NavigationBarItem.TitleDisplayMode
    private let loadingAccessibilityIdentifier: String
    @Binding private var state: UIState
    var onBack: (() -> Void)?
    var onClose: (() -> Void)?
    @ViewBuilder private let contentView: () -> Content
    
    
    @State private var alertData: AlertData?
    
    init(
        fileID: String = #fileID,
        iconBar: IconBar = .back,
        title: String = "",
        titleColor: Color = .black,
        titleDisplayMode: NavigationBarItem.TitleDisplayMode = .large,
        state: Binding<UIState> = .constant(.idle),
        loadingAccessibilityIdentifier: String = "base_loading_view",
        onBack: (() -> Void)? = nil,
        onClose: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content,
       
    ) {
        self.title = title
        self.iconBar = iconBar
        self.titleDisplayMode = titleDisplayMode
        self.loadingAccessibilityIdentifier = loadingAccessibilityIdentifier
        self._state = state
        self.onBack = onBack
        self.onClose = onClose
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
        .toolbar {
            
            ToolbarItem(placement: .navigationBarLeading) {
                buttonItemLeading
            }
            
            ToolbarItem(placement: .principal) {
                buttonItemLeading
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                buttonItemLeading
            }
        }
    }
    


    @ViewBuilder
    private var buttonItemLeading: some View {
        //        if #available(iOS 26.0, *) {  }
        switch iconBar {
        case .back:
            navigationButton(
                image: "ic_back_nav",
                action: {
                    onBack?() ?? dismiss()
                }
            )

        case .close:
            navigationButton(
                image: "ic_close_nav",
                action: {
                    onClose?() ?? dismiss()
                }
            )

        case .none:
            EmptyView()
        }
    }

    @ViewBuilder
    private func navigationButton(
        image: String,
        action: (() -> Void)?
    ) -> some View {
        Button {
            action?()
        } label: {
            Image(image)
                .renderingMode(.template)
//                .foregroundStyle(titleColor)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .disabled(action == nil)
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

