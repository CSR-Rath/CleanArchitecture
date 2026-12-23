//
//  CustomToolbarModifier.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import SwiftUI

// MARK: - Core Custom Toolbar Modifier
private struct CustomToolbarModifier<Leading: View, Trailing: View>: ViewModifier {
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing
    
    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    leading()
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    trailing()
                }
            }
    }
}

// MARK: - Back (Pop) & Close (Dismiss) Modifier
private struct ActionToolbarModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    
    let showBack: Bool
    let backIcon: String
    let onPop: (() -> Void)?
    
    let showClose: Bool
    let closeIcon: String
    let onDismiss: (() -> Void)?
    
    let color: Color
    
    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                if showBack {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {
                            if let onPop {
                                onPop()
                            } else {
                                dismiss() // Pops one screen in NavigationStack
                            }
                        } label: {
                            Image(systemName: backIcon)
                                .foregroundColor(color)
                        }
                    }
                }
                
                if showClose {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            if let onDismiss {
                                onDismiss()
                            } else {
                                dismiss() // Dismisses modal/sheet (or pass router.popToRoot())
                            }
                        } label: {
                            Image(systemName: closeIcon)
                                .foregroundColor(color)
                        }
                    }
                }
            }
    }
}

// MARK: - View Extensions
extension View {
    /// Custom leading and/or trailing views in the system `.toolbar`.
    func toolbarLeadingTrailing<Leading: View, Trailing: View>(
        @ViewBuilder leading: @escaping () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }
    ) -> some View {
        modifier(
            CustomToolbarModifier(
                leading: leading,
                trailing: trailing
            )
        )
    }
    
    /// Back button on the left (pops current screen by default, or calls `onPop`).
    func toolbarBack(
        showBack: Bool = true,
        icon: String = "chevron.left",
        color: Color = .primary,
        onPop: (() -> Void)? = nil
    ) -> some View {
        GlassBackButton(action: onPop)
//        modifier(
//            ActionToolbarModifier(
//                showBack: showBack,
//                backIcon: icon,
//                onPop: onPop,
//                showClose: false,
//                closeIcon: "",
//                onDismiss: nil,
//                color: color
//            )
//        )
    }
    
    /// Close button on the right (dismisses modal/sheet by default, or calls `onDismiss`).
    func toolbarClose(
        icon: String = "xmark",
        color: Color = .primary,
        onDismiss: (() -> Void)? = nil
    ) -> some View {
        modifier(
            ActionToolbarModifier(
                showBack: false,
                backIcon: "",
                onPop: nil,
                showClose: true,
                closeIcon: icon,
                onDismiss: onDismiss,
                color: color
            )
        )
    }
}

