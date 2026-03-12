import SwiftUI

struct WinScreenView: View {
    let state:      GameState
    let onNewHand:  () -> Void
    let onNewMatch: (Difficulty) -> Void
    let onMenu:     () -> Void

    @State private var appeared  = false
    @State private var newDiff:  Difficulty = .medium

    private var isHandOver: Bool  { state.phase == .handOver }
    private var isMatchOver: Bool { state.phase == .matchOver }
    private var playerWonHand: Bool { state.playerPhase2Tricks > state.aiPhase2Tricks }
    private var playerWonMatch: Bool { state.playerMatchScore >= 21 }

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .blur(radius: 2)

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 10) {
                    Text(isMatchOver ? matchTitle : handTitle)
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: titleColors,
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.5), radius: 6, y: 3)
                        .scaleEffect(appeared ? 1 : 0.5)
                        .opacity(appeared ? 1 : 0)

                    Text(subtitle)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                        .multilineTextAlignment(.center)
                        .opacity(appeared ? 1 : 0)
                }
                .padding(.top, 32)
                .padding(.horizontal, 24)

                // Score breakdown
                scoreCard
                    .padding(.top, 24)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)

                Spacer(minLength: 20)

                // Actions
                VStack(spacing: 12) {
                    if isHandOver {
                        actionButton(label: "Continue Hand →",
                                     style: .primary,
                                     action: onNewHand)
                    }
                    if isMatchOver {
                        // Difficulty for rematch
                        HStack(spacing: 8) {
                            ForEach(Difficulty.allCases) { d in
                                Button {
                                    withAnimation(.spring(response: 0.3)) { newDiff = d }
                                } label: {
                                    Text(d.rawValue)
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundStyle(newDiff == d ? .black : .white.opacity(0.7))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(
                                            newDiff == d ? Color.goldAccent : Color.white.opacity(0.12),
                                            in: Capsule()
                                        )
                                }
                            }
                        }
                        actionButton(label: "New Match",
                                     style: .primary) { onNewMatch(newDiff) }
                    }
                    actionButton(label: "Main Menu",
                                 style: .secondary,
                                 action: onMenu)
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 32)
                .opacity(appeared ? 1 : 0)
            }
            .frame(maxWidth: 380)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(
                        LinearGradient(
                            colors: [Color(red:0.06,green:0.10,blue:0.22),
                                     Color(red:0.03,green:0.06,blue:0.14)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .strokeBorder(Color.goldAccent.opacity(0.4), lineWidth: 1.5)
                    )
                    .shadow(color: .black.opacity(0.6), radius: 30, y: 10)
            )
            .padding(.horizontal, 20)
        }
        .onAppear {
            withAnimation(AC.winPop.delay(0.15)) { appeared = true }
            if playerWonHand || playerWonMatch {
                HapticManager.shared.playWin()
            }
        }
    }

    private var scoreCard: some View {
        HStack(spacing: 20) {
            scoreColumn(label: "YOU",
                        tricks: state.playerPhase2Tricks,
                        matchPoints: state.playerMatchScore)
            VStack(spacing: 4) {
                Text("PHASE 2")
                    .font(.system(size: 9, weight: .bold)).tracking(1.5)
                    .foregroundStyle(.white.opacity(0.4))
                Text("TRICKS")
                    .font(.system(size: 9, weight: .bold)).tracking(1.5)
                    .foregroundStyle(.white.opacity(0.4))
            }
            scoreColumn(label: "AI",
                        tricks: state.aiPhase2Tricks,
                        matchPoints: state.aiMatchScore)
        }
        .padding(.horizontal, 24).padding(.vertical, 18)
        .background(.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(Color.goldAccent.opacity(0.2), lineWidth: 1)
        )
        .padding(.horizontal, 24)
    }

    private func scoreColumn(label: String, tricks: Int, matchPoints: Int) -> some View {
        VStack(spacing: 2) {
            Text(label).font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Color.goldAccent.opacity(0.7)).tracking(2)
            Text("\(tricks)")
                .font(.system(size: 38, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Match: \(matchPoints)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Color.goldAccent.opacity(0.8))
        }
    }

    @ViewBuilder
    private func actionButton(label: String, style: ButtonStyle, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(style == .primary ? .black : Color.goldAccent)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    style == .primary
                    ? AnyShapeStyle(LinearGradient(colors: [Color.goldAccent, Color.chipGold],
                                                   startPoint: .topLeading,
                                                   endPoint: .bottomTrailing))
                    : AnyShapeStyle(Color.white.opacity(0.08)),
                    in: RoundedRectangle(cornerRadius: 14)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(
                            style == .primary ? Color.clear : Color.goldAccent.opacity(0.4),
                            lineWidth: 1
                        )
                )
        }
    }

    enum ButtonStyle { case primary, secondary }

    private var handTitle: String {
        playerWonHand ? "You Win! 🎉" : "AI Wins"
    }
    private var matchTitle: String {
        playerWonMatch ? "Match Won! 🏆" : "Match Lost"
    }
    private var subtitle: String {
        if isMatchOver {
            return playerWonMatch
                ? "First to 21 — you're the champion!"
                : "AI reached 21 first. Try again?"
        }
        let diff = abs(state.playerPhase2Tricks - state.aiPhase2Tricks)
        return playerWonHand
            ? "Won by \(diff) trick\(diff == 1 ? "" : "s") — \(state.playerPhase2Tricks) vs \(state.aiPhase2Tricks)"
            : "Lost by \(diff) trick\(diff == 1 ? "" : "s") — \(state.playerPhase2Tricks) vs \(state.aiPhase2Tricks)"
    }
    private var titleColors: [Color] {
        playerWonHand || playerWonMatch
            ? [Color.goldAccent, .white, Color.goldAccent]
            : [.white, Color(red:0.7,green:0.7,blue:0.8)]
    }
}
