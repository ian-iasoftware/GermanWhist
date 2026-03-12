import SwiftUI

struct RulesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.feltGreenDark.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        ForEach(rules, id: \.title) { section in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(section.title)
                                    .font(.system(size: 16, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.goldAccent)
                                Text(section.body)
                                    .font(.system(size: 14, weight: .regular, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.85))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(16)
                            .background(.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(Color.goldAccent.opacity(0.2), lineWidth: 1)
                            )
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Rules")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.feltGreenDark, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.goldAccent)
                }
            }
        }
    }

    private struct RuleSection { let title, body: String }

    private let rules: [RuleSection] = [
        RuleSection(title: "Overview",
            body: "German Whist is a classic two-player trick-taking card game. First player to 21 match points wins the match. Points are scored as the difference in Phase 2 tricks."),
        RuleSection(title: "The Deal",
            body: "A standard 52-card deck is used. Each player receives 13 cards. The remaining 26 form the stock. The top stock card is turned face-up — its suit is trump for the entire hand."),
        RuleSection(title: "Phase 1 — The Stock Phase (Tricks 1–13)",
            body: "The non-dealer leads first. Players must follow suit if possible; otherwise any card may be played. The winner takes the face-up stock card (visible to both players). The loser takes the next face-down stock card (unknown to the winner). The new top card is turned face-up. The trick winner leads next. This continues for 13 tricks until the stock is exhausted."),
        RuleSection(title: "Phase 2 — The Scoring Phase (Tricks 14–26)",
            body: "The final 13 tricks are played with whatever cards were accumulated in Phase 1. The same trick-taking rules apply. Only these 13 tricks count for scoring."),
        RuleSection(title: "Scoring",
            body: "The player winning more Phase 2 tricks wins the hand. The margin is added to the winner's match score (e.g., winning 8–5 scores +3 points). If both players win exactly 6.5 tricks — impossible since 13 tricks are played — the hand is a tie. First to 21 match points wins the match."),
        RuleSection(title: "Trick-Taking Rules",
            body: "• You must follow the led suit if you have any cards of that suit.\n• If you cannot follow suit, you may play any card including trump.\n• The highest trump wins if any trump was played.\n• Otherwise, the highest card of the led suit wins.\n• Aces are high (A K Q J 10 9 8 7 6 5 4 3 2)."),
        RuleSection(title: "AI Difficulties",
            body: "Easy: Plays random legal cards.\nMedium: Uses heuristics — wins tricks for valuable stock cards, dumps low cards otherwise.\nHard: Uses expert Phase 1 heuristics plus full minimax with alpha-beta pruning in Phase 2 (perfect information). Extremely strong.")
    ]
}
