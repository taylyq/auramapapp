import SwiftUI

extension Color {
    // Apple-centric Harmony Palette
    public static let auraGreen = Color(red: 0.18, green: 0.80, blue: 0.44)
    public static let auraRed = Color(red: 0.90, green: 0.30, blue: 0.26)
    public static let auraAmber = Color(red: 0.95, green: 0.60, blue: 0.15)
    public static let auraTeal = Color(red: 0.11, green: 0.73, blue: 0.73)
    public static let auraPurple = Color(red: 0.61, green: 0.34, blue: 0.82)
    public static let auraBlue = Color(red: 0.20, green: 0.60, blue: 0.86)
    public static let auraBgDark = Color(red: 0.08, green: 0.08, blue: 0.09)
    public static let auraCardDark = Color(red: 0.12, green: 0.12, blue: 0.14)
    
    // Hex Color Initializer
    public init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
