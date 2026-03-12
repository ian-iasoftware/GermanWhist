import SwiftUI
import SwiftData

struct GameView: View {
    let difficulty: Difficulty
    @Binding var route: AppRoute

    @State private var vm: GameViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(difficulty: Difficulty, route: Binding<AppRoute>) {
        self.difficulty = difficulty
        self._route = route
        self._vm = State(initialValue: GameViewModel(difficulty: difficulty))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                TableBackgroundView()

                VStack(spacing: 0) {
                    topBar(geo: geo)

                    Spacer(minLength: 8)

                    // Opponent hand
                    OpponentHandView(cardCount: vm.gameState.aiHand.count)
                        .padding(.top, 8)

                    Spacer(minLength: 4)

                    // Phase indicator + message
                    VStack(spacing: 6) {
                        PhaseIndicatorView(
                            phase:    vm.gameState.phase,
                            p1Tricks: vm.gameState.phase1TricksPlayed
                        )
                        MessageBar(message: vm.gameState.message)
                            .padding(.horizontal, 20)
                    }

                    Spacer(minLength: 6)

                    // Trick area + stock
                    HStack(spacing: 8) {
                        if vm.gameState.isPhase1 {
                            StockPileView(
                                stock: vm.gameState.stock,
                                trump: vm.gameState.trumpSuit,
                                phase: vm.gameState.phase
                            )
                        } else {
                            // Phase 2 trick counter
                            phase2TrickCounter
                        }

                        TrickAreaView(
                            trickCards: vm.gameState.currentTrickCards,
                            winner:     vm.gameState.lastTrickWinner,
                            trump:      vm.gameState.trumpSuit
                        )
                    }
                    .padding(.horizontal, 12)

                    Spacer(minLength: 6)

                    // "Play" button when card selected
                    if let card = vm.selectedCard {
                        playButton(card: card)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .move(edge: .bottom)),
                                removal: .opacity
                            ))
                            .padding(.bottom, 6)
                    }

                    // Player hand
                    HandView(
                        cards:        vm.gameState.playerHand,
                        legalCards:   vm.gameState.legalPlayerCards,
                        selectedCard: vm.selectedCard,
                        dealtCards:   vm.dealtCards,
                        trump:        vm.gameState.trumpSuit,
                        onSelect:     { vm.selectCard($0) },
                        onPlay:       { vm.humanPlays($0) }
                    )
                    .padding(.horizontal, 6)
                    .padding(.bottom, geo.safeAreaInsets.bottom + 8)
                }
            }
            .overlay(alignment: .top) {
                // Confetti for winning
                if vm.showWinScreen && vm.gameState.playerPhase2Tricks > vm.gameState.aiPhase2Tricks {
                    ConfettiView(trigger: vm.showWinScreen)
                        .id(vm.animationTriggerId)
                        .allowsHitTesting(false)
                }
                
                // Falling cards for losing
                if vm.showWinScreen && vm.gameState.playerPhase2Tricks < vm.gameState.aiPhase2Tricks {
                    LosingAnimationView(trigger: vm.showWinScreen)
                        .id(vm.animationTriggerId)
                        .allowsHitTesting(false)
                }
            }
            .overlay {
                if vm.showWinScreen {
                    WinScreenView(
                        state:      vm.gameState,
                        onNewHand:  { vm.startNewHand() },
                        onNewMatch: { d in vm.newMatch(difficulty: d) },
                        onMenu:     { route = .menu }
                    )
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 0.92)),
                        removal:   .opacity
                    ))
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.78), value: vm.showWinScreen)
            .onChange(of: vm.gameState.phase) { _, phase in
                if phase == .handOver || phase == .matchOver {
                    vm.saveSession(to: modelContext)
                }
            }
        }
    }

    // MARK: - Top bar
    private func topBar(geo: GeometryProxy) -> some View {
        HStack {
            Button {
                route = .menu
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.goldAccent)
                    .frame(width: 36, height: 36)
                    .background(.black.opacity(0.35), in: Circle())
            }
            .accessibilityLabel("Back to menu")

            Spacer()

            ScoreBoardView(
                playerScore: vm.gameState.playerMatchScore,
                aiScore:     vm.gameState.aiMatchScore,
                phase:       vm.gameState.phase,
                p2Player:    vm.gameState.playerPhase2Tricks,
                p2AI:        vm.gameState.aiPhase2Tricks,
                trumpSuit:   vm.gameState.trumpSuit
            )

            Spacer()

            // Difficulty badge
            Text(vm.gameState.difficulty.rawValue.uppercased())
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Color.goldAccent)
                .tracking(1.5)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.black.opacity(0.35), in: Capsule())
                .accessibilityLabel("Difficulty: \(vm.gameState.difficulty.rawValue)")
        }
        .padding(.horizontal, 16)
        .padding(.top, geo.safeAreaInsets.top + 8)
    }

    // MARK: - Phase 2 trick counter
    private var phase2TrickCounter: some View {
        VStack(spacing: 4) {
            Text("PHASE 2")
                .font(.system(size: 9, weight: .black, design: .rounded))
                .foregroundStyle(Color.goldAccent)
                .tracking(2)
            Text("\(vm.gameState.phase2TricksPlayed)/13")
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())

            HStack(spacing: 4) {
                Image(systemName: "person.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.6))
                Text("\(vm.gameState.playerPhase2Tricks)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("—")
                    .foregroundStyle(.white.opacity(0.4))
                Text("\(vm.gameState.aiPhase2Tricks)")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Image(systemName: "cpu")
                    .font(.system(size: 10))
                    .foregroundStyle(.white.opacity(0.6))
            }
            
            // Trump indicator
            HStack(spacing: 4) {
                Text("TRUMP:")
                    .font(.system(size: 8, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
                    .tracking(1)
                Text(vm.gameState.trumpSuit.symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(vm.gameState.trumpSuit.isRed ? .red : .white)
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.goldAccent.opacity(0.3), lineWidth: 1)
        )
    }

    // MARK: - Play button
    private func playButton(card: Card) -> some View {
        Button {
            vm.playSelectedCard()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "play.fill")
                    .font(.system(size: 14))
                Text("Play \(card.displayName)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 24).padding(.vertical, 11)
            .background(
                Capsule().fill(Color.goldAccent)
            )
            .shadow(color: Color.goldAccent.opacity(0.5), radius: 10)
        }
        .accessibilityLabel("Play \(card.displayName)")
    }
}
