import SwiftUI

/// The central area showing the cards played in the current trick.
struct TrickAreaView: View {
    let trickCards:   [PlayedCard]
    let winner:       Player?
    let trump:        Suit

    @State private var winnerFlash = false

    var body: some View {
        ZStack {
            // Table felt oval
            Ellipse()
                .fill(Color.feltGreenLight.opacity(0.5))
                .frame(width: 220, height: 120)
                .overlay(
                    Ellipse()
                        .strokeBorder(Color.goldAccent.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: .black.opacity(0.3), radius: 10)

            // Gold flash on trick win
            if winnerFlash {
                Ellipse()
                    .fill(Color.goldAccent.opacity(0.18))
                    .frame(width: 220, height: 120)
                    .transition(.opacity)
            }

            HStack(spacing: 30) {
                // AI's card (top of trick area)
                if let aiCard = trickCards.first(where: { $0.player == .ai }) {
                    CardView(card: aiCard.card)
                        .transition(.asymmetric(
                            insertion: .offset(y: -60).combined(with: .opacity),
                            removal: .scale(scale: 1.5).combined(with: .opacity)
                        ))
                }

                Spacer().frame(width: 4)

                // Player's card
                if let playerCard = trickCards.first(where: { $0.player == .human }) {
                    CardView(card: playerCard.card)
                        .transition(.asymmetric(
                            insertion: .offset(y: 60).combined(with: .opacity),
                            removal: .scale(scale: 1.5).combined(with: .opacity)
                        ))
                }
            }
            .animation(AC.playSpring, value: trickCards.count)

            // Trump indicator badge
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    trumpBadge
                }
            }
            .frame(width: 220, height: 120)
        }
        .onChange(of: winner) { _, w in
            if w != nil {
                withAnimation(AC.winPop) { winnerFlash = true }
                withAnimation(AC.winPop.delay(0.5)) { winnerFlash = false }
            }
        }
    }

    private var trumpBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "suit.diamond")
                .font(.system(size: 9))
            Text(trump.symbol)
                .font(.system(size: 13, weight: .bold))
        }
        .foregroundStyle(Color.goldAccent)
        .padding(.horizontal, 7).padding(.vertical, 3)
        .background(.black.opacity(0.55), in: Capsule())
        .offset(x: -6, y: 10)
        .accessibilityLabel("Trump suit: \(trump.displayName)")
    }
}
