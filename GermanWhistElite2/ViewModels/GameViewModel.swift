import SwiftUI
import SwiftData

@Observable
@MainActor
final class GameViewModel {

    // MARK: - Published state
    var gameState:     GameState
    var isAnimating:   Bool   = false
    var showWinScreen: Bool   = false
    var dealtCards:    Set<UUID> = []
    var playedCardIDs: Set<UUID> = []
    var selectedCard:  Card?  = nil
    var highlightLegal: Bool  = true

    // Animation triggers
    var trickFlashWinner: Player? = nil
    var phase2Started:    Bool    = false
    var handStartTime:    Date    = Date()
    var trickClearScheduled: Bool = false
    var animationTriggerId: UUID = UUID() // Changes to trigger win/lose animations

    // MARK: - Init
    init(difficulty: Difficulty) {
        self.gameState = GameState.newGame(difficulty: difficulty)
        Task { await dealAnimation() }
    }

    // MARK: - Human action
    func humanPlays(_ card: Card) {
        guard gameState.isPlayerTurn, !isAnimating else { return }
        guard !trickClearScheduled else { return } // Don't play if trick clear is pending
        guard gameState.legalPlayerCards.contains(card) else { return }

        selectedCard = nil
        SoundManager.shared.play(.cardPlay)
        HapticManager.shared.playCardPlay()

        let oldHandSize = gameState.playerHand.count

        withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
            GameEngine.humanPlay(card: card, state: &gameState)
        }

        // Animate any new cards that were added from the stock
        animateNewCardsInHand(oldSize: oldHandSize)

        // If trick is complete (both cards played), wait 1 second before clearing
        // The trick clear will schedule the next AI turn if needed
        if gameState.currentTrickCards.count == 2 {
            scheduleTrickClear()
        } else {
            // Human just led, AI must follow
            if !gameState.isPlayerTurn && gameState.phase != .handOver
                && gameState.phase != .matchOver {
                scheduleAITurn()
            }
        }

        checkPhaseTransition()
        checkEndConditions()
    }

    func selectCard(_ card: Card) {
        guard gameState.isPlayerTurn else { return }
        if gameState.legalPlayerCards.contains(card) {
            HapticManager.shared.playSelect()
            selectedCard = selectedCard?.id == card.id ? nil : card
        }
    }

    func playSelectedCard() {
        if let card = selectedCard { humanPlays(card) }
    }

    // MARK: - AI turn
    private func scheduleAITurn() {
        isAnimating = true
        Task {
            try? await Task.sleep(for: .seconds(gameState.difficulty.aiThinkDelay))
            await performAITurn()
        }
    }

    // MARK: - Trick clearing
    private func scheduleTrickClear() {
        guard !trickClearScheduled else { return }
        trickClearScheduled = true
        
        Task {
            try? await Task.sleep(for: .seconds(1.0))
            withAnimation(.easeOut(duration: 0.3)) {
                GameEngine.clearTrick(state: &gameState)
                trickClearScheduled = false
            }
            
            // After clearing, if it's AI's turn, schedule AI to play
            if !gameState.isPlayerTurn 
                && gameState.phase != .handOver
                && gameState.phase != .matchOver {
                scheduleAITurn()
            }
        }
    }

    private func performAITurn() async {
        defer { isAnimating = false }
        guard !gameState.isPlayerTurn else { return }
        guard !trickClearScheduled else { return } // Don't play if trick clear is pending

        SoundManager.shared.play(.cardPlay)
        HapticManager.shared.playCardPlay()

        let oldHandSize = gameState.playerHand.count

        withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
            GameEngine.aiPlay(state: &gameState)
        }

        // Animate any new cards that were added to player's hand from the stock
        animateNewCardsInHand(oldSize: oldHandSize)

        // If trick is complete (both cards played), wait 1 second before clearing
        // The trick clear will schedule the next AI turn if needed
        if gameState.currentTrickCards.count == 2 {
            scheduleTrickClear()
        } else {
            // AI just led, no need to schedule another turn yet
            // (Human will play, then AI will follow)
        }

        checkPhaseTransition()
        checkEndConditions()
    }

    // MARK: - Dealing animation
    private func dealAnimation() async {
        let allIDs = gameState.playerHand.map(\.id)
        for (i, id) in allIDs.enumerated() {
            try? await Task.sleep(for: .seconds(Double(i) * 0.07))
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                dealtCards.insert(id)
            }
        }
        SoundManager.shared.play(.shuffle)

        // If AI goes first, start AI turn after dealing
        if !gameState.isPlayerTurn {
            try? await Task.sleep(for: .seconds(0.5))
            await performAITurn()
        }
    }

    // MARK: - Animate new cards from stock
    private func animateNewCardsInHand(oldSize: Int) {
        let currentHand = gameState.playerHand
        
        // Find cards that weren't in dealtCards before (new cards from stock)
        let newCards = currentHand.filter { !dealtCards.contains($0.id) }
        
        // Animate them in with a slight delay
        Task {
            try? await Task.sleep(for: .seconds(0.3))
            for card in newCards {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                    dealtCards.insert(card.id)
                }
                try? await Task.sleep(for: .seconds(0.1))
            }
        }
    }

    // MARK: - Phase transitions
    private func checkPhaseTransition() {
        if gameState.phase == .phase2 && !phase2Started {
            phase2Started = true
            SoundManager.shared.play(.trumpReveal)
            HapticManager.shared.playPhaseChange()
        }
    }

    private func checkEndConditions() {
        if gameState.phase == .handOver || gameState.phase == .matchOver {
            print("🎊 GAME ENDING - Cards in trick: \(gameState.currentTrickCards.count)")
            print("🎊 Final Score: Player \(gameState.playerPhase2Tricks) - AI \(gameState.aiPhase2Tricks)")
            
            SoundManager.shared.play(gameState.playerPhase2Tricks > gameState.aiPhase2Tricks ? .win : .lose)
            HapticManager.shared.playGameEnd()
            
            // Clear trick cards immediately to prevent rendering issues
            Task { @MainActor in
                // Wait for trick display
                try? await Task.sleep(for: .seconds(1.0))
                
                // Clear cards
                withAnimation(.easeOut(duration: 0.3)) {
                    GameEngine.clearTrick(state: &gameState)
                }
                
                // Show win screen
                try? await Task.sleep(for: .seconds(0.3))
                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                    showWinScreen = true
                    animationTriggerId = UUID() // Trigger win/lose animation
                }
            }
        }
    }

    // MARK: - New hand / restart
    func startNewHand() {
        withAnimation(.easeInOut(duration: 0.4)) {
            showWinScreen  = false
            phase2Started  = false
            dealtCards     = []
            selectedCard   = nil
            trickClearScheduled = false
        }
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation {
                gameState = GameEngine.newHand(from: gameState)
                handStartTime = Date()
            }
            await dealAnimation()
        }
    }

    func newMatch(difficulty: Difficulty) {
        withAnimation(.easeInOut(duration: 0.4)) {
            showWinScreen = false
            phase2Started  = false
            dealtCards     = []
            selectedCard   = nil
            trickClearScheduled = false
        }
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            withAnimation {
                gameState     = GameState.newGame(difficulty: difficulty)
                handStartTime = Date()
            }
            await dealAnimation()
        }
    }

    // MARK: - Helpers
    var isLegalToPlay: (Card) -> Bool {
        { [weak self] card in
            guard let self else { return false }
            return self.gameState.legalPlayerCards.contains(card)
        }
    }

    var trumpSymbol: String { gameState.trumpSuit.symbol }
    var trumpName:   String { gameState.trumpSuit.displayName }

    func saveSession(to context: ModelContext) {
        let duration = Date().timeIntervalSince(handStartTime)
        let won      = gameState.playerMatchScore > gameState.aiMatchScore
        let session  = GameSession(
            date:         Date(),
            difficulty:   gameState.difficulty.rawValue,
            playerScore:  gameState.playerMatchScore,
            aiScore:      gameState.aiMatchScore,
            won:          won,
            phase2Tricks: gameState.playerPhase2Tricks,
            duration:     duration
        )
        context.insert(session)
        try? context.save()
    }
}
