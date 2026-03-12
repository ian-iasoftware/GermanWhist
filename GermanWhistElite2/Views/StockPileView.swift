import SwiftUI

/// Shows the face-down stock pile and the face-up card beside it.
struct StockPileView: View {
    let stock:     [Card]   // full stock array; last = face-up
    let trump:     Suit
    let phase:     GamePhase

    @State private var revealed = false

    private var faceUpCard:    Card? { stock.last }
    private var faceDownCount: Int   { max(0, stock.count - 1) }

    var body: some View {
        HStack(spacing: 20) {
            // Face-down pile
            ZStack {
                ForEach(0..<min(faceDownCount, 5), id: \.self) { i in
                    CardBackView(width: 60, height: 86)
                        .offset(x: CGFloat(i) * 0.5, y: CGFloat(-i) * 0.5)
                }
            }
            .frame(width: 60, height: 86)
            .overlay(
                Text("\(faceDownCount)")
                    .font(Theme.bodyFont(size: 12))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(.black.opacity(0.55), in: Capsule())
                    .offset(x: 0, y: 46),
                alignment: .center
            )
            .accessibilityLabel("Stock: \(faceDownCount) face-down cards")

            // Divider
            Rectangle()
                .fill(Color.goldAccent.opacity(0.4))
                .frame(width: 1, height: 80)

            // Face-up card (trump indicator)
            if let card = faceUpCard {
                VStack(spacing: 4) {
                    CardView(card: card, isSmall: true)
                        .scaleEffect(revealed ? 1 : 0.3)
                        .opacity(revealed ? 1 : 0)
                        .onAppear {
                            withAnimation(AC.flipSpring.delay(0.3)) {
                                revealed = true
                            }
                            SoundManager.shared.play(.trumpReveal)
                        }
                        .onChange(of: card.id) { _, _ in
                            revealed = false
                            withAnimation(AC.flipSpring.delay(0.1)) { revealed = true }
                        }

                    Text("TRUMP")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.goldAccent)
                        .tracking(1.5)
                }
                .accessibilityLabel("Trump indicator: \(card.displayName) — \(card.suit.displayName) is trump")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.black.opacity(0.25))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.goldAccent.opacity(0.25), lineWidth: 1)
                )
        )
        .opacity(phase == .phase1 ? 1 : 0)
        .animation(.easeOut(duration: 0.5), value: phase)
    }
}
