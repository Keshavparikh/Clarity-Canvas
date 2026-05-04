//
//  DesignSystem.swift
//  Syllact Survivor
//

import SwiftUI

// MARK: - Spacing

struct Spacing {
    static let xs = 4.0
    static let sm = 8.0
    static let md = 16.0
    static let lg = 24.0
    static let xl = 32.0
    static let base = 12.0
    static let containerPadding = 16.0
}

// MARK: - Radius

struct Radius {
    static let sm = 8.0
    static let md = 12.0
    static let lg = 16.0
    static let xl = 24.0
}

// MARK: - Typography

struct AppFont {
    static func h1() -> Font { .system(size: 34, weight: .bold) }
    static func h2() -> Font { .system(size: 28, weight: .bold) }
    static func bodyMd() -> Font { .system(size: 16) }
    static func bodyLg() -> Font { .system(size: 18) }
    static func labelCaps() -> Font { .system(size: 12, weight: .semibold) }
}

// MARK: - Color Palette

extension Color {
    static let focusBlue = Color(hex: "131B2E")
    static let focusBlueSoft = Color(hex: "131B2E").opacity(0.2)
    static let focusBlueDim = Color(hex: "131B2E").opacity(0.5)
    
    static let panicRed = Color(hex: "BA1A1A")
    static let panicRedSoft = Color(hex: "FFDAD6")
    
    static let cautionAmber = Color(hex: "B87500")
    static let cautionAmberSoft = Color(hex: "FFDEAD6")
    
    static let growthGreen = Color(hex: "006E2D")
    static let growthGreenSoft = Color(hex: "D4EDDA")
    
    static let outline = Color(hex: "E5E7EB")
    static let outlineVariant = Color(hex: "D1D5DB")
    
    static let surfaceBase = Color(hex: "FCF8FA")
    static let surfaceHighest = Color(hex: "FFFFFF")
    static let surfaceLowest = Color(hex: "F3F1F6")
    static let surfaceMid = Color(hex: "F9FAFB")
    
    static let onSurface = Color(hex: "111827")
    static let onSurfaceVariant = Color(hex: "4B5563")
    
    static let white = Color.white
    static let black = Color.black
    static let primary = Color.black
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (21-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        // Re-implementing a cleaner version of the original logic to ensure it works
        let cleanedHex = hex.count == 6 ? hex : (hex.count == 3 ? "00\(hex)" : hex)
        var rgb: UInt64 = 0
        Scanner(string: cleanedHex).scanHexInt64(&rgb)
        
        let rF = Double((rgb & 0xFF0000) >> 16) / 255.0
        let gF = Double((rgb & 0x00FF00) >> 8) / 255.0
        let bF = Double(rgb & 0x0000FF) / 255.0
        
        if hex.count == 8 {
            let aF = Double((rgb & 0xFF000000) >> 24) / 255.0
            self.init(.sRGB, red: rF, green: gF, blue: bF, opacity: aF)
        } else {
            self.init(.sRGB, red: rF, green: gF, blue: bF, opacity: 1.0)
        }
    }
}


// MARK: - View Modifiers
extension View {
    func cardLevel1(cornerRadius: CGFloat = 16) -> some View {
        self.background(Color.surfaceLowest)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.outlineVariant.opacity(0.5), lineWidth: 0.5)
            )
    }
}

