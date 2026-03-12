import Foundation

/// Pure functions that advance GameState — no UI dependencies.
struct GameEngine {

    // MARK: - Player plays a card

    /// Called when the human plays a card. Returns updated state or nil if illegal.
    @discardableResult
    static func humanPlay(card: Card, state: inout GameState) -> Bool {
        let legal = RuleEngine.legalCards(
            from: state.playerHand,
            ledSuit: state.leadCard?.card.suit,
            trump: state.trumpSuit
        )
        guard legal.contains(card) else { return false }

        print("👤 PLAYER about to play - Hand size: \(state.playerHand.count)")
        state.playerHand.removeAll { $0.id == card.id }
        print("👤 PLAYER played \(card.displayName) - Hand size now: \(state.playerHand.count)")
        state.currentTrickCards.append(PlayedCard(player: .human, card: card))
        
        if state.isPhase2 {
            print("▶️ HUMAN played \(card.displayName) - Hand now: \(state.playerHand.count) cards")
        }

        if state.currentTrickCards.count == 2 {
            resolveTrick(&state)
        } else {
            // Human led, AI must follow
            state.isPlayerTurn = false
        }
        return true
    }

    // MARK: - AI plays a card

    static func aiPlay(state: inout GameState) {
        // Safety: Don't try to play if AI has no cards
        guard !state.aiHand.isEmpty else {
            print("⚠️ AI has no cards to play!")
            return
        }
        
        print("🎲 AI about to play - Hand size: \(state.aiHand.count)")
        let card = AIPlayer.chooseCard(state: state)
        state.aiHand.removeAll { $0.id == card.id }
        print("🎲 AI played \(card.displayName) - Hand size now: \(state.aiHand.count)")
        state.currentTrickCards.append(PlayedCard(player: .ai, card: card))
        
        if state.isPhase2 {
            print("▶️ AI played \(card.displayName) - Hand now: \(state.aiHand.count) cards")
        }

        if state.currentTrickCards.count == 2 {
            resolveTrick(&state)
        } else if state.playerHand.isEmpty && state.aiHand.isEmpty {
            // Final card of the game - both players have no cards left
            // AI just played its last card as a lead, player has no cards to follow
            // This means AI wins the last trick by default
            print("🎴 FINAL TRICK - AI led with last card, player has no cards")
            resolveTrick(&state)
        } else {
            // AI led, human must follow
            state.isPlayerTurn = true
        }
    }

    // MARK: - Resolve completed trick

    private static func resolveTrick(_ state: inout GameState) {
        guard state.currentTrickCards.count == 2 else { return }

        let lead   = state.currentTrickCards[0]
        let follow = state.currentTrickCards[1]

        let winner = RuleEngine.winner(
            leadCard:   lead.card,
            followCard: follow.card,
            trump:      state.trumpSuit,
            leader:     lead.player
        )
        let loser: Player = winner == .human ? .ai : .human

        state.lastTrickWinner = winner

        if state.isPhase1 {
            resolvePhase1Trick(winner: winner, loser: loser, state: &state)
        } else {
            resolvePhase2Trick(winner: winner, state: &state)
        }

        // Set up for next trick (DON'T clear cards yet - ViewModel will do it after delay)
        state.currentLeader     = winner
        state.isPlayerTurn      = winner == .human
    }
    
    /// Clear the trick cards after they've been displayed
    static func clearTrick(state: inout GameState) {
        print("🧹 CLEARING TRICK - had \(state.currentTrickCards.count) cards")
        state.currentTrickCards = []
    }

    // MARK: - Phase 1 trick resolution

    private static func resolvePhase1Trick(winner: Player, loser: Player,
                                           state: inout GameState) {
        let trickNum = state.phase1TricksPlayed + 1
        print("📦 Phase 1 Trick #\(trickNum) - Stock has \(state.stock.count) cards before distribution")
        
        // Winner takes the face-up card (stock.last)
        if let faceUp = state.stock.last {
            state.stock.removeLast()
            addCard(faceUp, to: winner, state: &state)
            state.lastWonCardInfo = "Won: \(faceUp.displayName)"
            print("📦   Winner (\(winner == .human ? "PLAYER" : "AI")) gets face-up: \(faceUp.displayName)")
        }

        // Loser takes the top face-down card (which is now second-to-last, before the new face-up)
        // We need to take from the END of the array, but leave the new face-up card (stock.last)
        if state.stock.count >= 2 {
            // Take second-to-last (top of face-down pile)
            let hidden = state.stock[state.stock.count - 2]
            state.stock.remove(at: state.stock.count - 2)
            addCard(hidden, to: loser, state: &state)
            print("📦   Loser (\(loser == .human ? "PLAYER" : "AI")) gets face-down card")
        } else if state.stock.count == 1 {
            // Last trick of Phase 1: only 1 card left, loser gets it
            let lastCard = state.stock.removeLast()
            addCard(lastCard, to: loser, state: &state)
            print("📦   Loser (\(loser == .human ? "PLAYER" : "AI")) gets last card: \(lastCard.displayName)")
        }
        
        print("📦   After: Player has \(state.playerHand.count), AI has \(state.aiHand.count), Stock has \(state.stock.count)")

        state.phase1TricksPlayed += 1

        // Stock exhausted → Phase 2
        if state.stock.isEmpty {
            state.phase = .phase2
            state.message = "Phase 2 — every trick counts now!"
            print("🎯 PHASE 2 STARTING")
            print("🎯 Player hand size: \(state.playerHand.count)")
            print("🎯 AI hand size: \(state.aiHand.count)")
            print("🎯 Phase 1 tricks played: \(state.phase1TricksPlayed)")
            print("===")
        } else {
            // New face-up card is now stock.last (already in place)
            let newFace = state.stock.last!
            state.message = winner == .human
                ? "You won that trick! Stock shows: \(newFace.displayName)"
                : "AI won that trick. Stock shows: \(newFace.displayName)"
        }

        // Sort player hand for readability
        state.playerHand = sortHand(state.playerHand, trump: state.trumpSuit)
    }

    // MARK: - Phase 2 trick resolution

    private static func resolvePhase2Trick(winner: Player, state: inout GameState) {
        // Debug: Before counting
        print("🔍 [BEFORE] Phase 2 Trick - Player tricks: \(state.playerPhase2Tricks), AI tricks: \(state.aiPhase2Tricks)")
        print("🔍 [BEFORE] Hand sizes - Player: \(state.playerHand.count), AI: \(state.aiHand.count)")
        
        if winner == .human {
            state.playerPhase2Tricks += 1
        } else {
            state.aiPhase2Tricks += 1
        }

        let total = state.playerPhase2Tricks + state.aiPhase2Tricks
        
        // Debug: After counting
        print("🔍 [AFTER] Phase 2 Trick #\(total) - Player tricks: \(state.playerPhase2Tricks), AI tricks: \(state.aiPhase2Tricks)")
        print("🔍 [AFTER] Hand sizes - Player: \(state.playerHand.count), AI: \(state.aiHand.count)")
        print("🔍 Winner: \(winner == .human ? "PLAYER" : "AI")")
        print("---")

        // Both players start Phase 2 with 13 cards each, so there should be exactly 13 tricks
        if total >= 13 {
            print("🏁 HAND OVER - Final: Player \(state.playerPhase2Tricks) - AI \(state.aiPhase2Tricks)")
            // Hand over
            scoreHand(&state)
        } else {
            state.message = winner == .human
                ? "You won! (\(state.playerPhase2Tricks)-\(state.aiPhase2Tricks))"
                : "AI won. (\(state.playerPhase2Tricks)-\(state.aiPhase2Tricks))"
        }
    }

    // MARK: - Score hand

    private static func scoreHand(_ state: inout GameState) {
        let pTricks = state.playerPhase2Tricks
        let aTricks = state.aiPhase2Tricks
        let diff    = abs(pTricks - aTricks)

        if pTricks > aTricks {
            state.playerMatchScore += diff
            state.message = "You win this hand! +\(diff) points (\(pTricks)-\(aTricks))"
        } else if aTricks > pTricks {
            state.aiMatchScore += diff
            state.message = "AI wins this hand. +\(diff) to AI (\(pTricks)-\(aTricks))"
        } else {
            state.message = "Tie! No points scored."
        }

        if state.playerMatchScore >= 21 || state.aiMatchScore >= 21 {
            state.phase = .matchOver
        } else {
            state.phase = .handOver
        }
    }

    // MARK: - New hand

    static func newHand(from state: GameState) -> GameState {
        var next = GameState.newGame(difficulty: state.difficulty)
        next.playerMatchScore = state.playerMatchScore
        next.aiMatchScore     = state.aiMatchScore
        return next
    }

    // MARK: - Helpers

    private static func addCard(_ card: Card, to player: Player, state: inout GameState) {
        let before = player == .human ? state.playerHand.count : state.aiHand.count
        if player == .human {
            state.playerHand.append(card)
        } else {
            state.aiHand.append(card)
        }
        let after = player == .human ? state.playerHand.count : state.aiHand.count
        print("    🔧 addCard: \(player == .human ? "PLAYER" : "AI") \(card.displayName) - hand: \(before) → \(after)")
    }

    private static func sortHand(_ hand: [Card], trump: Suit) -> [Card] {
        let order: [Suit] = [trump, .spades, .hearts, .diamonds, .clubs].filter { $0 != trump }
        let suitOrder = [trump] + order.dropFirst()
        return hand.sorted {
            let si = suitOrder.firstIndex(of: $0.suit) ?? 4
            let sj = suitOrder.firstIndex(of: $1.suit) ?? 4
            if si != sj { return si < sj }
            return $0.rank > $1.rank
        }
    }
}
