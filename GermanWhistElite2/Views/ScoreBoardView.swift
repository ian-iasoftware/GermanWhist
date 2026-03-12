import SwiftUI

struct ScoreBoardView: View {
    let playerScore:  Int
    let aiScore:      Int
    let phase:        GamePhase
    let p2Player:     Int
    let p2AI:         Int
    let trumpSuit:    Suit

    @State private var pScoreDisplay: Int = 0
    @State private var aScoreDisplay: Int = 0

    var body: some View {
        HStack(spacing: 0) {
            scoreColumn(label: "YOU", score: playerScore,
                        p2Tricks: p2Player, isLeading: playerScore >= aiScore,
                        align: .leading)

            Divider()
                .frame(width: 1, height: 56)
                .background(Color.goldAccent.opacity(0.4))
                .padding(.horizontal, 10)

            scoreColumn(label: "AI", score: aiScore,
                        p2Tricks: p2AI, isLeading: aiScore > playerScore,
                        align: .trailing)
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(.black.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .strokeBorder(Color.goldAccent.opacity(0.3), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Score: You \(playerScore), AI \(aiScore). Match target: 21 points.")
    }

    private func scoreColumn(label: String, score: Int, p2Tricks: Int,
                             isLeading: Bool, align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Color.goldAccent.opacity(0.8))
                .tracking(2)

            Text("\(score)")
                .font(.system(size: 32, weight: .black, design: .rounded))
                .foregroundStyle(isLeading ? Color.goldAccent : .white)
                .contentTransition(.numericText())
                .animation(.spring(response: 0.4), value: score)

            if phase == .phase2 {
                Text("Tricks: \(p2Tricks)")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    .transition(.opacity.combined(with: .scale))
            }
        }
        .frame(width: 70)
        .animation(AC.gentleEase, value: phase)
    }
}

// MARK: - Phase indicator
struct PhaseIndicatorView: View {
    let phase:     GamePhase
    let p1Tricks:  Int

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(phase == .phase1 ? Color.goldAccent : Color.goldAccent.opacity(0.25))
                .frame(width: 8, height: 8)
            Text(phaseLabel)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
            if phase == .phase1 {
                Text("Trick \(p1Tricks + 1)/13")
                    .font(.system(size: 11, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            Circle()
                .fill(phase == .phase2 ? Color.goldAccent : Color.goldAccent.opacity(0.25))
                .frame(width: 8, height: 8)
        }
        .padding(.horizontal, 14).padding(.vertical, 6)
        .background(.black.opacity(0.35), in: Capsule())
        .animation(AC.gentleEase, value: phase)
        .accessibilityLabel(phaseLabel)
    }

    private var phaseLabel: String {
        switch phase {
        case .phase1:   return "Phase 1 — Stock"
        case .phase2:   return "Phase 2 — Scoring"
        case .handOver: return "Hand Over"
        case .matchOver: return "Match Over"
        }
    }
}

// MARK: - Message bar
struct MessageBar: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 13, weight: .medium, design: .rounded))
            .foregroundStyle(.white.opacity(0.8))
            .lineLimit(2)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16).padding(.vertical, 7)
            .background(.black.opacity(0.35), in: Capsule())
            .animation(.easeInOut(duration: 0.3), value: message)
    }
}
