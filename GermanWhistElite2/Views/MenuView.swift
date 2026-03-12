import SwiftUI

struct MenuView: View {
    @Binding var route: AppRoute
    @State private var selectedDifficulty: Difficulty = .medium
    @State private var showingRules = false
    @State private var showingSettings = false
    @State private var logoScale: CGFloat = 0.7
    @State private var cardsDealt = false
    @State private var prefs = UserPreferences.shared

    var body: some View {
        GeometryReader { geo in
            ZStack {
                TableBackgroundView()

                VStack(spacing: 0) {
                    Spacer()

                    // Logo & title
                    VStack(spacing: 8) {
                        // Decorative card fan
                        ZStack {
                            ForEach(Array(previewCards.enumerated()), id: \.offset) { i, card in
                                CardView(card: card, isSmall: true)
                                    .rotationEffect(.degrees(Double(i - 2) * 15))
                                    .offset(x: CGFloat(i - 2) * 22, y: abs(Double(i - 2)) * 8)
                                    .zIndex(Double(i))
                                    .scaleEffect(cardsDealt ? 1 : 0.3)
                                    .opacity(cardsDealt ? 1 : 0)
                                    .animation(
                                        AC.dealSpring.delay(Double(i) * 0.12),
                                        value: cardsDealt
                                    )
                            }
                        }
                        .frame(height: 100)
                        .padding(.bottom, 8)

                        Text("GERMAN WHIST")
                            .font(.system(size: 30, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.goldAccent, .white, Color.goldAccent],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .tracking(4)
                            .shadow(color: .black.opacity(0.5), radius: 4, y: 2)
                            .scaleEffect(logoScale)

                        Text("E L I T E")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.goldAccent.opacity(0.7))
                            .tracking(8)
                    }

                    Spacer(minLength: 32)

                    // Difficulty picker
                    VStack(spacing: 14) {
                        Text("DIFFICULTY")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.goldAccent.opacity(0.7))
                            .tracking(3)

                        HStack(spacing: 10) {
                            ForEach(Difficulty.allCases) { diff in
                                difficultyButton(diff)
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer(minLength: 24)

                    // Deal button
                    Button {
                        HapticManager.shared.playPhaseChange()
                        withAnimation(.spring(response: 0.4)) {
                            route = .game(selectedDifficulty)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "suit.spade.fill")
                                .font(.system(size: 18))
                            Text("DEAL CARDS")
                                .font(.system(size: 18, weight: .black, design: .rounded))
                                .tracking(2)
                            Image(systemName: "suit.spade.fill")
                                .font(.system(size: 18))
                        }
                        .foregroundStyle(.black)
                        .frame(maxWidth: 260)
                        .padding(.vertical, 18)
                        .background(
                            LinearGradient(
                                colors: [Color.goldAccent, Color.chipGold, Color.goldAccent],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ),
                            in: RoundedRectangle(cornerRadius: 18)
                        )
                        .shadow(color: Color.goldAccent.opacity(0.55), radius: 18, y: 6)
                    }
                    .padding(.horizontal, 40)
                    .accessibilityLabel("Deal cards — start \(selectedDifficulty.rawValue) game")

                    Spacer(minLength: 20)

                    // Secondary buttons
                    HStack(spacing: 12) {
                        secondaryButton(icon: "chart.bar.fill", label: "Stats") {
                            route = .stats
                        }
                        secondaryButton(icon: "book.fill", label: "Rules") {
                            showingRules = true
                        }
                        secondaryButton(icon: "gearshape.fill", label: "Settings") {
                            showingSettings = true
                        }
                    }
                    .padding(.horizontal, 40)

                    Spacer(minLength: geo.safeAreaInsets.bottom + 20)
                }
            }
            .sheet(isPresented: $showingRules) {
                RulesView()
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .onAppear {
                withAnimation(AC.dealSpring.delay(0.2)) { logoScale = 1 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    cardsDealt = true
                }
                SoundManager.shared.play(.bgMusic)
            }
        }
    }

    private func difficultyButton(_ diff: Difficulty) -> some View {
        let selected = selectedDifficulty == diff
        return Button {
            HapticManager.shared.playSelect()
            withAnimation(.spring(response: 0.3)) { selectedDifficulty = diff }
        } label: {
            VStack(spacing: 4) {
                Text(diff.rawValue)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                Text(diffEmoji(diff))
                    .font(.system(size: 18))
            }
            .foregroundStyle(selected ? .black : .white.opacity(0.75))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selected ? Color.goldAccent : Color.white.opacity(0.12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(
                                selected ? Color.clear : Color.white.opacity(0.18),
                                lineWidth: 1
                            )
                    )
            )
            .scaleEffect(selected ? 1.04 : 1.0)
        }
        .accessibilityLabel("\(diff.rawValue): \(diff.description)")
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func secondaryButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                Text(label)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(Color.goldAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(Color.goldAccent.opacity(0.3), lineWidth: 1)
            )
        }
        .accessibilityLabel(label)
    }

    private func diffEmoji(_ diff: Difficulty) -> String {
        switch diff { case .easy: return "😌"; case .medium: return "🎯"; case .hard: return "🔥" }
    }

    private var previewCards: [Card] {
        [Card(suit: .spades, rank: .ace), Card(suit: .hearts, rank: .king),
         Card(suit: .diamonds, rank: .queen), Card(suit: .clubs, rank: .jack),
         Card(suit: .spades, rank: .ten)]
    }
}
