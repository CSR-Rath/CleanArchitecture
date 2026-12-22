//
//  Extension + Binding.swift
//  CleanArchitecture
//
//  Created by Sophearath.chhan on 10/21/26.
//

import SwiftUI

extension Binding {
    /// True while the value equals `target`. Setting false resets it to nil.
    func isCase<T: Equatable>(_ target: T) -> Binding<Bool> where Value == T? {
        Binding<Bool>(
            get: { wrappedValue == target },
            set: { isPresented in
                // Only clear our own case, not one set in the meantime
                if !isPresented, wrappedValue == target {
                    wrappedValue = nil
                }
            }
        )
    }
}
