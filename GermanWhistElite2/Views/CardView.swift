import SwiftUI

// MARK: - Card face view
struct CardView: View {
    let card:       Card
    var isSelected: Bool   = false
    var isLegal:    Bool   = true
    var isFaceUp:   Bool   = true
    var isSmall:    Bool   = false

    @State private var flipDegree: Double = 0
    @State private var appeared   = false

    private var width:  CGFloat { isSmall ? 52 : Theme.cardWidth  }
    private var height: CGFloat { isSmall ? 74 : Theme.cardHeight }

    var body: some View {
        ZStack {
            if flipDegree < 90 {
                cardFront
                    .rotation3DEffect(.degrees(flipDegree), axis: (0, 1, 0))
            } else {
                CardBackView(width: width, height: height)
                    .rotation3DEffect(.degrees(flipDegree - 180), axis: (0, 1, 0))
            }
        }
        .legalHighlight(isLegal: isLegal && isFaceUp, isSelected: isSelected)
        .cardShadow()
        .opacity(appeared ? 1 : 0)
        .scaleEffect(appeared ? 1 : 0.4)
        .onAppear {
            withAnimation(AC.dealSpring.delay(Double.random(in: 0...0.05))) {
                appeared = true
            }
            if !isFaceUp {
                flipDegree = 180
            }
        }
        .onChange(of: isFaceUp) { _, newVal in
            withAnimation(AC.flipSpring) {
                flipDegree = newVal ? 0 : 180
            }
        }
        .accessibilityElement()
        .accessibilityLabel(isFaceUp ? card.displayName : "Card face down")
        .accessibilityAddTraits(isLegal ? .isButton : [])
    }

    // MARK: - Card front
    private var cardFront: some View {
        ZStack {
            // Base
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(Color.cardCream)

            // Shine overlay
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [.white.opacity(0.35), .clear, .clear, .white.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Border
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .strokeBorder(Color.black.opacity(0.18), lineWidth: 0.5)

            // Content
            cardContent
        }
        .frame(width: width, height: height)
    }

    private var cardContent: some View {
        let color: Color = card.suit.isRed ? .cardRed : .cardBlack
        let rankSize: CGFloat = isSmall ? 13 : 16
        let suitSize: CGFloat = isSmall ? 16 : 26

        return ZStack {
            // Top-left rank + suit
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: -2) {
                        Text(card.rank.symbol)
                            .font(.system(size: rankSize, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                        Text(card.suit.symbol)
                            .font(.system(size: rankSize - 2, weight: .regular))
                            .foregroundStyle(color)
                    }
                    .padding(.leading, 5)
                    .padding(.top, 5)
                    Spacer()
                }
                Spacer()
                // Bottom-right (rotated)
                HStack {
                    Spacer()
                    VStack(alignment: .trailing, spacing: -2) {
                        Text(card.suit.symbol)
                            .font(.system(size: rankSize - 2, weight: .regular))
                            .foregroundStyle(color)
                        Text(card.rank.symbol)
                            .font(.system(size: rankSize, weight: .bold, design: .rounded))
                            .foregroundStyle(color)
                    }
                    .rotationEffect(.degrees(180))
                    .padding(.trailing, 5)
                    .padding(.bottom, 5)
                }
            }

            // Centre suit symbol
            Text(card.suit.symbol)
                .font(.system(size: suitSize, weight: .regular))
                .foregroundStyle(color.opacity(0.85))
        }
    }
}

// MARK: - Card back
struct CardBackView: View {
    var width:  CGFloat = Theme.cardWidth
    var height: CGFloat = Theme.cardHeight

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.08,green:0.12,blue:0.38),
                                 Color(red:0.04,green:0.06,blue:0.22)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Inner decorative border
            RoundedRectangle(cornerRadius: Theme.cardCorner - 3)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.goldAccent, Color.goldDark, Color.goldAccent],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .padding(4)

            // Cross-hatch pattern
            Canvas { ctx, size in
                let spacing: CGFloat = 8
                ctx.opacity = 0.12
                var x: CGFloat = 0
                while x < size.width {
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + size.height, y: size.height))
                    ctx.stroke(path, with: .color(.white), lineWidth: 0.5)
                    x += spacing
                }
                var y: CGFloat = 0
                while y < size.height {
                    var path = Path()
                    path.move(to: CGPoint(x: 0, y: y))
                    path.addLine(to: CGPoint(x: size.width, y: y + size.width))
                    ctx.stroke(path, with: .color(.white), lineWidth: 0.5)
                    y += spacing
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner - 2))
            .padding(5)

            // Centre ornament
            Text("♠")
                .font(.system(size: width * 0.32))
                .foregroundStyle(
                    LinearGradient(colors: [.goldAccent, .goldDark],
                                   startPoint: .top, endPoint: .bottom)
                )
                .opacity(0.7)

            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .strokeBorder(Color.black.opacity(0.3), lineWidth: 0.5)

            // Shine
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.12), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
        .frame(width: width, height: height)
    }
}

// MARK: - Preview helpers
#Preview {
    HStack(spacing: 12) {
        CardView(card: Card(suit: .hearts,   rank: .ace),   isLegal: true)
        CardView(card: Card(suit: .spades,   rank: .king),  isLegal: false)
        CardView(card: Card(suit: .diamonds, rank: .ten),   isLegal: true, isFaceUp: false)
        CardBackView()
    }
    .padding()
    .background(Color.feltGreenDark)
}
