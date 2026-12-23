//
//  Extension + Color.swift
//  CleanArchitecture
//
//  Created by Rath! on 24/8/24.
//

import UIKit
import SwiftUI

extension Color {
    

    
    // MARK: - Brand
    static let primaryColor = dynamic(light: #colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1), dark: #colorLiteral(red: 0.1960784346, green: 0.3411764801, blue: 0.1019607857, alpha: 1))
    static let secondaryColor = dynamic(light: #colorLiteral(red: 0.01680417731, green: 0.1983509958, blue: 1, alpha: 1), dark: #colorLiteral(red: 0.01680417731, green: 0.1983509958, blue: 1, alpha: 1)).opacity(0.15)
    
    // MARK: - Text
    static let textPrimaryColor = dynamic(light: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1), dark: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1))
    static let textSecondaryColor = dynamic(light: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1), dark: #colorLiteral(red: 0, green: 0, blue: 0, alpha: 1)).opacity(0.5)
    static let textTertiaryColor = dynamic(light: #colorLiteral(red: 0.4756349325, green: 0.4756467342, blue: 0.4756404161, alpha: 1), dark: #colorLiteral(red: 0.4756349325, green: 0.4756467342, blue: 0.4756404161, alpha: 1))
    
    // MARK: - Background
    static let backgroundColor = dynamic(light: #colorLiteral(red: 0.9607843137, green: 0.9607843137, blue: 0.9607843137, alpha: 1), dark: #colorLiteral(red: 0.9607843137, green: 0.9607843137, blue: 0.9607843137, alpha: 1))
    static let surfaceColor = dynamic(light: #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1), dark: #colorLiteral(red: 1, green: 1, blue: 1, alpha: 1))
    static let borderColor = dynamic(light: #colorLiteral(red: 0.5741485357, green: 0.5741624236, blue: 0.574154973, alpha: 1), dark: #colorLiteral(red: 0.5741485357, green: 0.5741624236, blue: 0.574154973, alpha: 1))
    static let tabBarColor = dynamic(light: #colorLiteral(red: 0.5741485357, green: 0.5741624236, blue: 0.574154973, alpha: 1), dark: #colorLiteral(red: 0.5741485357, green: 0.5741624236, blue: 0.574154973, alpha: 1))
    
    // MARK: - Status and actions
    static let warningColor = dynamic(light: #colorLiteral(red: 1, green: 0.8323456645, blue: 0.4732058644, alpha: 1), dark: #colorLiteral(red: 1, green: 0.816, blue: 0.392, alpha: 1))
    static let errorColor = dynamic(light: #colorLiteral(red: 1, green: 0.345, blue: 0.278, alpha: 1), dark: #colorLiteral(red: 1, green: 0.435, blue: 0.380, alpha: 1))
    static let editColor = dynamic(light: #colorLiteral(red: 0, green: 0.991, blue: 1, alpha: 1), dark: #colorLiteral(red: 0.302, green: 0.922, blue: 0.933, alpha: 1))
    static let addColor = dynamic(light: #colorLiteral(red: 0.01680417731, green: 0.1983509958, blue: 1, alpha: 1), dark: #colorLiteral(red: 0.01680417731, green: 0.1983509958, blue: 1, alpha: 1))
    static let deleteColor = dynamic(light: #colorLiteral(red: 0.573, green: 0, blue: 0.231, alpha: 1), dark: #colorLiteral(red: 0.573, green: 0, blue: 0.231, alpha: 1))
    

    static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
    
    init(hex: String) {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# \n"))
        let value = UInt64(s, radix: 16) ?? 0
        let rgba = s.count == 8 ? value : (value << 8) | 0xFF
        
        self.init(.sRGB,
                  red: Double((rgba >> 24) & 0xFF) / 255,
                  green: Double((rgba >> 16) & 0xFF) / 255,
                  blue: Double((rgba >> 8) & 0xFF) / 255,
                  opacity: Double(rgba & 0xFF) / 255)
    }
    
}


extension UIColor {
    
    static let primaryColor = dynamic(light: #colorLiteral(red: 0.01680417731, green: 0.1983509958, blue: 1, alpha: 1), dark: #colorLiteral(red: 0.0175893195, green: 0.1995114684, blue: 1, alpha: 1))
    
    static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? dark : light }
    }
}

// MARK: - Appearance
enum AppearanceMode: String {
    case system = "System"
    case light = "Light Mode"
    case dark = "Dark Mode"
    
    static let userDefaultsKey = "AppearanceMode"
    
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}
