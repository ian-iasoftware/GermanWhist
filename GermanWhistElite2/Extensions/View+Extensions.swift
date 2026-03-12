import SwiftUI

extension View {
    /// Conditionally applies a modifier (useful for Reduce Motion).
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool,
                              transform: (Self) -> Content) -> some View {
        if condition { transform(self) } else { self }
    }

    /// Applies a transform only when reduce motion is OFF.
    @ViewBuilder
    func withMotion<Content: View>(_ transform: (Self) -> Content) -> some View {
        self // motion is handled per-view via @Environment
    }
}

extension Animation {
    static func reducedIfNeeded(_ animation: Animation, reduced: Bool) -> Animation {
        reduced ? .linear(duration: 0.01) : animation
    }
}

extension Color {
    /// Hex initializer for quick colour constants
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red:   Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8)  & 0xFF) / 255,
            blue:  Double( hex        & 0xFF) / 255,
            opacity: alpha
        )
    }
}

extension Array where Element: Identifiable {
    mutating func remove(_ element: Element) {
        removeAll { $0.id == element.id }
    }
}
