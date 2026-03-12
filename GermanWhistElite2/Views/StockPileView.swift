import SwiftUI

/// Shows the face-down stock pile and the face-up card (prize for winning the trick).
struct StockPileView: View {
    let stock:     [Card]   // full stock array; last = face-up card (prize)
    let trump:     Suit
    let phase:     GamePhase

    @State private var revealed = false
    @State private var prefs = UserPreferences.shared

    private var faceUpCard:    Card? { stock.last }
    private var faceDownCount: Int   { max(0, stock.count - 1) }

    var body: some View {
        VStack(spacing: 8) {
            // Trump suit indicator (static)
            HStack(spacing: 6) {
                Text("TRUMP:")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .tracking(1)
                
                Text(trump.symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(trump.isRed ? .red : .white)
                
                Text(trump.displayName.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.goldAccent)
                    .tracking(1)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(.black.opacity(0.4), in: Capsule())
            
            HStack(spacing: 12) {
                // Face-down pile
                ZStack {
                    ForEach(0..<min(faceDownCount, 5), id: \.self) { i in
                        CardBackView(width: 50, height: 72, style: prefs.cardBackStyle)
                            .offset(x: CGFloat(i) * 0.5, y: CGFloat(-i) * 0.5)
                    }
                }
                .frame(width: 50, height: 72)
                .overlay(
                    Text("\(faceDownCount)")
                        .font(Theme.bodyFont(size: 11))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 5).padding(.vertical, 2)
                        .background(.black.opacity(0.55), in: Capsule())
                        .offset(x: 0, y: 38),
                    alignment: .center
                )
                .accessibilityLabel("Stock: \(faceDownCount) face-down cards")

                // Divider
                Rectangle()
                    .fill(Color.goldAccent.opacity(0.4))
                    .frame(width: 1, height: 70)

                // Face-up card (prize for winning this trick)
                if let card = faceUpCard {
                    VStack(spacing: 3) {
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

                        Text("PRIZE")
                            .font(.system(size: 7, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.goldAccent)
                            .tracking(1.2)
                    }
                    .accessibilityLabel("Playing for: \(card.displayName)")
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(.black.opacity(0.25))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color.goldAccent.opacity(0.25), lineWidth: 1)
                    )
            )
        }
        .opacity(phase == .phase1 ? 1 : 0)
        .animation(.easeOut(duration: 0.5), value: phase)
    }
}
