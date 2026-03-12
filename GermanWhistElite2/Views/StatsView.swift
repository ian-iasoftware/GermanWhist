import SwiftUI
import SwiftData

struct StatsView: View {
    @Binding var route: AppRoute
    @Query(sort: \GameSession.date, order: .reverse) private var sessions: [GameSession]

    var body: some View {
        ZStack {
            TableBackgroundView()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button { route = .menu } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.goldAccent)
                            .frame(width: 36, height: 36)
                            .background(.black.opacity(0.35), in: Circle())
                    }
                    Spacer()
                    Text("STATISTICS")
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Color.goldAccent)
                        .tracking(3)
                    Spacer()
                    Color.clear.frame(width: 36, height: 36)
                }
                .padding(.horizontal, 16)
                .padding(.top, 60)

                if sessions.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "suit.spade")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.goldAccent.opacity(0.4))
                        Text("No games played yet")
                            .font(Theme.bodyFont())
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            // Summary cards
                            HStack(spacing: 12) {
                                statCard(label: "Played", value: "\(sessions.count)")
                                statCard(label: "Won", value: "\(sessions.filter(\.won).count)")
                                statCard(label: "Win %",
                                         value: "\(Int(Double(sessions.filter(\.won).count) / Double(sessions.count) * 100))%")
                            }
                            .padding(.horizontal, 16)

                            // Best streak
                            let streak = longestStreak(sessions)
                            if streak > 0 {
                                HStack {
                                    Image(systemName: "flame.fill").foregroundStyle(.orange)
                                    Text("Best streak: \(streak) wins")
                                        .font(Theme.bodyFont())
                                        .foregroundStyle(.white.opacity(0.8))
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                            }

                            // Recent games list
                            VStack(spacing: 8) {
                                Text("RECENT GAMES")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundStyle(Color.goldAccent.opacity(0.6))
                                    .tracking(2)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal, 4)

                                ForEach(sessions.prefix(20)) { session in
                                    sessionRow(session)
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 40)
                        }
                        .padding(.top, 20)
                    }
                }
            }
        }
    }

    private func statCard(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(Color.goldAccent)
            Text(label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.6))
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .strokeBorder(Color.goldAccent.opacity(0.25), lineWidth: 1))
    }

    private func sessionRow(_ s: GameSession) -> some View {
        HStack {
            Image(systemName: s.won ? "trophy.fill" : "xmark.circle")
                .foregroundStyle(s.won ? Color.goldAccent : Color.gray)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(s.won ? "Victory" : "Defeat")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(s.won ? .white : .white.opacity(0.5))
                Text(s.date.formatted(.dateTime.month().day().hour().minute()))
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.white.opacity(0.4))
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(s.playerScore) – \(s.aiScore)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                Text(s.difficulty)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.goldAccent.opacity(0.6))
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(.black.opacity(0.25), in: RoundedRectangle(cornerRadius: 10))
    }

    private func longestStreak(_ sessions: [GameSession]) -> Int {
        var best = 0, current = 0
        for s in sessions.reversed() {
            if s.won { current += 1; best = max(best, current) }
            else { current = 0 }
        }
        return best
    }
}
