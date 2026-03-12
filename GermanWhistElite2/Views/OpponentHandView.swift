import SwiftUI

/// Shows AI's hand as face-down fanned cards with subtle float animation.
struct OpponentHandView: View {
    let cardCount: Int
    @State private var floatOffset: CGFloat = 0
    @State private var prefs = UserPreferences.shared

    var body: some View {
        ZStack {
            ForEach(0..<cardCount, id: \.self) { idx in
                CardBackView(style: prefs.cardBackStyle)
                    .rotationEffect(.degrees(fanAngle(idx: idx)))
                    .offset(x: fanOffset(idx: idx), y: floatOffset)
                    .zIndex(Double(idx))
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 3)
            }
        }
        .frame(height: 100)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 2.4).repeatForever(autoreverses: true)
            ) {
                floatOffset = -5
            }
        }
        .accessibilityElement()
        .accessibilityLabel("Opponent hand: \(cardCount) cards")
    }

    private func fanAngle(idx: Int) -> Double {
        guard cardCount > 1 else { return 0 }
        let spread = min(Double(cardCount) * 2.8, 24.0)
        let step   = spread / Double(cardCount - 1)
        return -spread/2 + step * Double(idx)
    }

    private func fanOffset(idx: Int) -> CGFloat {
        guard cardCount > 1 else { return 0 }
        let spread: CGFloat = min(CGFloat(cardCount) * 36, 360)
        let step = spread / CGFloat(cardCount - 1)
        return -spread/2 + step * CGFloat(idx)
    }
}
