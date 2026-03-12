import SwiftUI

// MARK: - Color Theme
extension Color {
    static let feltGreen      = Color(red: 0.05, green: 0.28, blue: 0.10)
    static let feltGreenLight = Color(red: 0.07, green: 0.35, blue: 0.13)
    static let feltGreenDark  = Color(red: 0.02, green: 0.18, blue: 0.06)
    static let goldAccent     = Color(red: 0.90, green: 0.75, blue: 0.28)
    static let goldDark       = Color(red: 0.65, green: 0.50, blue: 0.10)
    static let cardCream      = Color(red: 0.98, green: 0.97, blue: 0.92)
    static let cardRed        = Color(red: 0.82, green: 0.12, blue: 0.12)
    static let cardBlack      = Color(red: 0.08, green: 0.08, blue: 0.10)
    static let leatherBrown   = Color(red: 0.20, green: 0.10, blue: 0.04)
    static let chipGold       = Color(red: 0.88, green: 0.72, blue: 0.22)
}

// MARK: - Theme constants
enum Theme {
    // Colors
    static let tableGreen   = Color.feltGreenDark
    static let gold         = Color.goldAccent
    static let accent       = Color.goldAccent

    // Card dimensions
    static let cardWidth:  CGFloat = 70
    static let cardHeight: CGFloat = 100
    static let cardCorner: CGFloat = 8

    // Fonts
    static func rankFont(size: CGFloat = 18) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func headingFont(size: CGFloat = 22) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }
    static func bodyFont(size: CGFloat = 14) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    // Shadows
    static let cardShadow = Shadow(color: .black.opacity(0.45), radius: 8, x: 2, y: 4)
    static let glowShadow = Shadow(color: Color.goldAccent.opacity(0.6), radius: 12, x: 0, y: 0)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - View modifiers
extension View {
    func cardShadow() -> some View {
        self.shadow(color: .black.opacity(0.45), radius: 8, x: 2, y: 4)
    }
    func goldGlow() -> some View {
        self.shadow(color: Color.goldAccent.opacity(0.7), radius: 10)
    }
    func legalHighlight(isLegal: Bool, isSelected: Bool) -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCorner + 2)
                    .strokeBorder(
                        isSelected ? Color.goldAccent :
                        isLegal   ? Color.white.opacity(0.5) : Color.clear,
                        lineWidth: isSelected ? 3 : 1.5
                    )
            )
            .scaleEffect(isSelected ? 1.08 : 1.0)
            .offset(y: isSelected ? -12 : isLegal ? -4 : 0)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: isSelected)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: isLegal)
    }
}
