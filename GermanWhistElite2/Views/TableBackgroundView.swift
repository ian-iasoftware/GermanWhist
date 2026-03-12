import SwiftUI

/// The lush casino-felt table background.
struct TableBackgroundView: View {
    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base dark green
                Color.feltGreenDark

                // Radial felt gradient (lighter at center)
                RadialGradient(
                    colors: [
                        Color(red: 0.06, green: 0.32, blue: 0.13),
                        Color(red: 0.03, green: 0.20, blue: 0.07),
                        Color(red: 0.01, green: 0.12, blue: 0.04)
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: geo.size.height * 0.9
                )

                // Felt noise texture
                Canvas { ctx, size in
                    for _ in 0..<2000 {
                        let x = CGFloat.random(in: 0...size.width)
                        let y = CGFloat.random(in: 0...size.height)
                        let b = Double.random(in: 0.02...0.07)
                        ctx.opacity = b
                        ctx.fill(
                            Path(ellipseIn: CGRect(x: x, y: y, width: 1, height: 1)),
                            with: .color(.white)
                        )
                    }
                }
                .allowsHitTesting(false)

                // Leather border frame
                RoundedRectangle(cornerRadius: 24)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color(red: 0.35, green: 0.18, blue: 0.06),
                                Color(red: 0.18, green: 0.08, blue: 0.02),
                                Color(red: 0.40, green: 0.22, blue: 0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 14
                    )
                    .padding(2)

                // Gold inner trim
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.goldAccent, Color.goldDark, Color.goldAccent,
                                     Color.goldDark, Color.goldAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
                    .padding(15)

                // Subtle inner shadow at edges
                RadialGradient(
                    colors: [.clear, .black.opacity(0.22)],
                    center: .center,
                    startRadius: geo.size.height * 0.35,
                    endRadius: geo.size.height * 0.75
                )
                .allowsHitTesting(false)
            }
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}
