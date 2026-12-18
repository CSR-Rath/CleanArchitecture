//
//  UIState.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/9/26.
//

import Foundation

// MARK: - UIState Enum
enum UIState: Equatable {
    case idle
    case loading
    case shimmerLoading
    case info(message: String, leftBtn: ButtonInfo? = nil, rightBtn: ButtonInfo)
    case failed(message: String)
    case failedAction(message: String, leftBtn: ButtonInfo? = nil, rightBtn: ButtonInfo)
}

// MARK: - Convenience
extension UIState {
    /// Build a failed state straight from any Error.
    static func failed(_ error: Error) -> UIState {
        .failed(message: error.userMessage)
    }

    static func failedAction(
        error: Error,
        leftBtn: ButtonInfo? = nil,
        rightBtn: ButtonInfo
    ) -> UIState {
        .failedAction(message: error.userMessage, leftBtn: leftBtn, rightBtn: rightBtn)
    }

    var isShimmer: Bool {
        self == .shimmerLoading
    }

    var isLoadingOverlay: Bool {
        self == .loading
    }
}

// MARK: - Button Info Model
struct ButtonInfo: Equatable, Identifiable {
    let id: UUID
    let title: String
    let action: (() -> Void)?

    init(id: UUID = UUID(), title: String, action: (() -> Void)? = nil) {
        self.id = id
        self.title = title
        self.action = action
    }

    static func == (lhs: ButtonInfo, rhs: ButtonInfo) -> Bool {
        lhs.id == rhs.id && lhs.title == rhs.title
    }
}
