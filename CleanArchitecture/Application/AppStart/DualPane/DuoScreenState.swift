//
//  DuoScreenState.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 12/23/26.
//


import UIKit

enum DuoScreenState {
    case isPortrait    // Duo, inner screen, portrait
    case isOuter       // Duo, outer (folded) screen
    case isLandScape   // Duo, inner screen, landscape
    case notSupported  // Not a Duo
}

enum DuoDetector {
    /// Shortest side in points that separates the inner screen from the outer one.
    /// Based on pre-launch screen specs: confirm it on your device or Simulator.
    static let innerMinSide: CGFloat = 550

    @MainActor
    static func state(for size: CGSize) -> DuoScreenState {
        guard isIPhoneDuo else { return .notSupported }

        let screen = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.screen.bounds.size ?? size

        guard min(screen.width, screen.height) >= innerMinSide else { return .isOuter }
        return size.width > size.height ? .isLandScape : .isPortrait
    }
}
