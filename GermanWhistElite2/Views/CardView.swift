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
    @State private var prefs = UserPreferences.shared

    private var width:  CGFloat { isSmall ? 52 : Theme.cardWidth  }
    private var height: CGFloat { isSmall ? 74 : Theme.cardHeight }

    var body: some View {
        ZStack {
            if flipDegree < 90 {
                cardFront
                    .rotation3DEffect(.degrees(flipDegree), axis: (0, 1, 0))
            } else {
                CardBackView(width: width, height: height, style: prefs.cardBackStyle)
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
    var style:  CardBackStyle = .classic

    var body: some View {
        Group {
            switch style {
            case .classic:
                classicBack
            case .royal:
                royalBack
            case .geometric:
                geometricBack
            case .elegant:
                elegantBack
            case .modern:
                modernBack
            case .vintage:
                vintageBack
            }
        }
        .frame(width: width, height: height)
    }
    
    // MARK: - Classic (original design)
    private var classicBack: some View {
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

            RoundedRectangle(cornerRadius: Theme.cardCorner - 3)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.goldAccent, Color.goldDark, Color.goldAccent],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
                .padding(4)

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

            Text("♠")
                .font(.system(size: width * 0.32))
                .foregroundStyle(
                    LinearGradient(colors: [.goldAccent, .goldDark],
                                   startPoint: .top, endPoint: .bottom)
                )
                .opacity(0.7)

            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .strokeBorder(Color.black.opacity(0.3), lineWidth: 0.5)

            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.12), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
    }
    
    // MARK: - Royal (red and gold with crown)
    private var royalBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.5,green:0.0,blue:0.0),
                                 Color(red:0.3,green:0.0,blue:0.0)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Ornate border
            RoundedRectangle(cornerRadius: Theme.cardCorner - 3)
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.goldAccent, Color.goldDark],
                        startPoint: .top, endPoint: .bottom
                    ),
                    lineWidth: 2
                )
                .padding(3)
            
            // Diamond pattern
            Canvas { ctx, size in
                let spacing: CGFloat = 12
                ctx.opacity = 0.15
                var y: CGFloat = -spacing
                while y < size.height + spacing {
                    var x: CGFloat = -spacing
                    while x < size.width + spacing {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: y - 6))
                        path.addLine(to: CGPoint(x: x + 6, y: y))
                        path.addLine(to: CGPoint(x: x, y: y + 6))
                        path.addLine(to: CGPoint(x: x - 6, y: y))
                        path.closeSubpath()
                        ctx.fill(path, with: .color(.goldAccent))
                        x += spacing
                    }
                    y += spacing
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner - 2))
            .padding(6)
            
            // Crown symbol
            Text("♔")
                .font(.system(size: width * 0.35))
                .foregroundStyle(
                    LinearGradient(colors: [.goldAccent, .goldDark],
                                   startPoint: .top, endPoint: .bottom)
                )
                .opacity(0.8)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.15), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
    }
    
    // MARK: - Geometric (modern triangles)
    private var geometricBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.1,green:0.15,blue:0.2),
                                 Color(red:0.05,green:0.08,blue:0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Triangular pattern
            Canvas { ctx, size in
                let spacing: CGFloat = 16
                ctx.opacity = 0.2
                var y: CGFloat = 0
                var offset: CGFloat = 0
                while y < size.height {
                    var x: CGFloat = offset
                    while x < size.width + spacing {
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: y))
                        path.addLine(to: CGPoint(x: x + spacing/2, y: y + spacing))
                        path.addLine(to: CGPoint(x: x - spacing/2, y: y + spacing))
                        path.closeSubpath()
                        ctx.fill(path, with: .color(.cyan))
                        x += spacing
                    }
                    y += spacing
                    offset = offset == 0 ? spacing/2 : 0
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner - 2))
            .padding(4)
            
            // Center diamond
            ZStack {
                ForEach(0..<3) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.cyan.opacity(0.4), lineWidth: 1.5)
                        .frame(width: width * 0.25 + CGFloat(i) * 8,
                               height: width * 0.25 + CGFloat(i) * 8)
                        .rotationEffect(.degrees(45))
                }
            }
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.1), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
    }
    
    // MARK: - Elegant (art deco style)
    private var elegantBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.15,green:0.08,blue:0.25),
                                 Color(red:0.08,green:0.04,blue:0.15)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            // Art deco rays
            Canvas { ctx, size in
                ctx.opacity = 0.15
                let center = CGPoint(x: size.width/2, y: size.height/2)
                for i in 0..<24 {
                    let angle = Double(i) * .pi / 12
                    var path = Path()
                    path.move(to: center)
                    path.addLine(to: CGPoint(
                        x: center.x + cos(angle) * size.width,
                        y: center.y + sin(angle) * size.height
                    ))
                    ctx.stroke(path, with: .color(.purple), lineWidth: 1)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner - 2))
            
            // Concentric circles
            ForEach(1..<5) { i in
                Circle()
                    .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                    .frame(width: CGFloat(i) * width * 0.15,
                           height: CGFloat(i) * width * 0.15)
            }
            
            // Center gem
            Text("♦")
                .font(.system(size: width * 0.28))
                .foregroundStyle(
                    LinearGradient(colors: [.purple, Color(red:0.4,green:0.0,blue:0.6)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .opacity(0.7)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .strokeBorder(
                    LinearGradient(colors: [.purple.opacity(0.5), .clear],
                                   startPoint: .top, endPoint: .bottom),
                    lineWidth: 2
                )
                .padding(3)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.12), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
    }
    
    // MARK: - Modern (minimalist gradient)
    private var modernBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.0,green:0.3,blue:0.5),
                                 Color(red:0.0,green:0.15,blue:0.3),
                                 Color(red:0.1,green:0.0,blue:0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Subtle dot pattern
            Canvas { ctx, size in
                let spacing: CGFloat = 8
                ctx.opacity = 0.08
                var y: CGFloat = spacing/2
                while y < size.height {
                    var x: CGFloat = spacing/2
                    while x < size.width {
                        ctx.fill(
                            Circle().path(in: CGRect(x: x-1, y: y-1, width: 2, height: 2)),
                            with: .color(.white)
                        )
                        x += spacing
                    }
                    y += spacing
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCorner - 2))
            
            // Simple center emblem
            Circle()
                .stroke(Color.white.opacity(0.25), lineWidth: 2)
                .frame(width: width * 0.35, height: width * 0.35)
            
            Circle()
                .fill(Color.white.opacity(0.15))
                .frame(width: width * 0.12, height: width * 0.12)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 1)
                .padding(4)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.15), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
    }
    
    // MARK: - Vintage (old-fashioned ornate)
    private var vintageBack: some View {
        ZStack {
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(
                    LinearGradient(
                        colors: [Color(red:0.35,green:0.25,blue:0.15),
                                 Color(red:0.25,green:0.18,blue:0.10)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            // Vintage border pattern
            RoundedRectangle(cornerRadius: Theme.cardCorner - 2)
                .strokeBorder(Color(red:0.6,green:0.5,blue:0.3), lineWidth: 3)
                .padding(2)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner - 4)
                .strokeBorder(Color(red:0.5,green:0.4,blue:0.2), lineWidth: 1)
                .padding(6)
            
            // Ornate corner flourishes
            Canvas { ctx, size in
                ctx.opacity = 0.4
                let cornerSize: CGFloat = size.width * 0.15
                
                // Draw decorative corners
                for (x, y) in [(0.0, 0.0), (size.width, 0.0), (0.0, size.height), (size.width, size.height)] {
                    var path = Path()
                    if x == 0 && y == 0 {
                        path.move(to: CGPoint(x: 10, y: 10))
                        path.addCurve(
                            to: CGPoint(x: 10 + cornerSize, y: 10),
                            control1: CGPoint(x: 10 + cornerSize/3, y: 10 - 5),
                            control2: CGPoint(x: 10 + cornerSize*2/3, y: 10 + 5)
                        )
                        path.move(to: CGPoint(x: 10, y: 10))
                        path.addCurve(
                            to: CGPoint(x: 10, y: 10 + cornerSize),
                            control1: CGPoint(x: 10 - 5, y: 10 + cornerSize/3),
                            control2: CGPoint(x: 10 + 5, y: 10 + cornerSize*2/3)
                        )
                    }
                    ctx.stroke(path, with: .color(Color(red:0.7,green:0.6,blue:0.4)), lineWidth: 2)
                }
            }
            
            // Center ornament
            VStack(spacing: 4) {
                Text("♣")
                    .font(.system(size: width * 0.18))
                Text("♥")
                    .font(.system(size: width * 0.18))
                Text("♠")
                    .font(.system(size: width * 0.18))
            }
            .foregroundStyle(
                LinearGradient(colors: [Color(red:0.7,green:0.6,blue:0.4), Color(red:0.5,green:0.4,blue:0.2)],
                               startPoint: .top, endPoint: .bottom)
            )
            .opacity(0.6)
            
            RoundedRectangle(cornerRadius: Theme.cardCorner)
                .fill(LinearGradient(
                    colors: [.white.opacity(0.08), .clear],
                    startPoint: .topLeading, endPoint: .center
                ))
        }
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
