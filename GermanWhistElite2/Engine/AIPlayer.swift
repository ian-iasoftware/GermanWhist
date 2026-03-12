import Foundation

/// AI card-selection logic across three difficulty levels.
struct AIPlayer {

    // MARK: - Public entry point

    static func chooseCard(state: GameState) -> Card {
        let legal = RuleEngine.legalCards(
            from: state.aiHand,
            ledSuit: state.leadCard?.card.suit,
            trump: state.trumpSuit
        )
        
        // Safety: If no legal cards or empty hand, return first card from hand if it exists
        guard !legal.isEmpty else {
            return state.aiHand.first ?? Card(suit: .spades, rank: .two)
        }

        switch state.difficulty {
        case .easy:   return easyChoice(legal: legal)
        case .medium: return mediumChoice(legal: legal, state: state)
        case .hard:   return hardChoice(legal: legal, state: state)
        }
    }

    // MARK: - Easy: random legal card

    private static func easyChoice(legal: [Card]) -> Card {
        guard let card = legal.randomElement() else {
            return Card(suit: .spades, rank: .two) // Fallback (should never happen)
        }
        return card
    }

    // MARK: - Medium: heuristics

    private static func mediumChoice(legal: [Card], state: GameState) -> Card {
        let trump = state.trumpSuit

        // ── Phase 1 heuristic ───────────────────────────────────────────────
        if state.isPhase1, let faceUp = state.faceUpCard {
            let faceUpValue = faceUpCardValue(faceUp, trump: trump)

            if let lead = state.leadCard {
                // AI is following
                return mediumFollow(legal: legal, lead: lead.card, faceUpValue: faceUpValue,
                                    trump: trump)
            } else {
                // AI is leading
                return mediumLead(legal: legal, trump: trump)
            }
        }

        // ── Phase 2 heuristic ───────────────────────────────────────────────
        if let lead = state.leadCard {
            return mediumFollow(legal: legal, lead: lead.card, faceUpValue: 10,
                                trump: trump)
        } else {
            return mediumLead(legal: legal, trump: trump)
        }
    }

    private static func mediumFollow(legal: [Card], lead: Card, faceUpValue: Int,
                                     trump: Suit) -> Card {
        // If face-up card is valuable, try to win
        if faceUpValue >= 3 {
            if let winner = RuleEngine.lowestBeating(lead, in: legal, trump: trump,
                                                      ledSuit: lead.suit) {
                return winner
            }
        }
        // Otherwise dump the lowest card
        return legal.min { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)
    }

    private static func mediumLead(legal: [Card], trump: Suit) -> Card {
        // Lead highest non-trump if available, else highest trump
        let nonTrump = legal.filter { $0.suit != trump }
        let pool     = nonTrump.isEmpty ? legal : nonTrump
        return pool.max { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)
    }

    private static func faceUpCardValue(_ card: Card, trump: Suit) -> Int {
        card.suit == trump ? card.rank.pointValue + 4 : card.rank.pointValue
    }

    // MARK: - Hard: Phase-1 expert heuristic + Phase-2 minimax

    private static func hardChoice(legal: [Card], state: GameState) -> Card {
        if state.isPhase1 {
            return hardPhase1(legal: legal, state: state)
        } else {
            return hardPhase2Minimax(legal: legal, state: state)
        }
    }

    // ── Hard Phase 1: sophisticated heuristic ──────────────────────────────

    private static func hardPhase1(legal: [Card], state: GameState) -> Card {
        let trump = state.trumpSuit
        guard let faceUp = state.faceUpCard else {
            return mediumChoice(legal: legal, state: state)
        }

        let faceUpValue = faceUpCardValue(faceUp, trump: trump)
        let wantToWin   = faceUpValue >= 4  // J+ or trump 9+

        if let lead = state.leadCard {
            // AI is following
            let canBeatCards = legal.filter {
                $0.beats(lead.card, trump: trump, ledSuit: lead.card.suit)
            }
            let cannotBeat = legal.filter {
                !$0.beats(lead.card, trump: trump, ledSuit: lead.card.suit)
            }

            if wantToWin {
                // Win with cheapest winning card
                if let cheap = cheapestWinner(canBeatCards, ledSuit: lead.card.suit,
                                               trump: trump, lead: lead.card) {
                    return cheap
                }
            } else {
                // Lose with cheapest non-winning card
                if let dump = cannotBeat.min(by: { $0.rank < $1.rank }) {
                    return dump
                }
                // Must win — use cheapest
                return legal.min { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)
            }
            return legal.min { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)

        } else {
            // AI is leading
            if wantToWin {
                // Lead a high card to take control
                let nonTrump = legal.filter { $0.suit != trump }
                let pool     = nonTrump.isEmpty ? legal : nonTrump
                return pool.max { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)
            } else {
                // Lead low to lose this trick
                let nonTrump = legal.filter { $0.suit != trump }
                let pool     = nonTrump.isEmpty ? legal : nonTrump
                return pool.min { $0.rank < $1.rank } ?? legal.first ?? Card(suit: .spades, rank: .two)
            }
        }
    }

    private static func cheapestWinner(_ winners: [Card], ledSuit: Suit,
                                       trump: Suit, lead: Card) -> Card? {
        // Prefer cheapest trump if lead was non-trump, else cheapest of led suit
        let trumpWins = winners.filter { $0.suit == trump }
        let suitWins  = winners.filter { $0.suit == ledSuit }
        if lead.suit != trump, let t = trumpWins.min(by: { $0.rank < $1.rank }) {
            return t
        }
        if let s = suitWins.min(by: { $0.rank < $1.rank }) { return s }
        return winners.min { $0.rank < $1.rank }
    }

    // ── Hard Phase 2: full alpha-beta minimax ──────────────────────────────
    // Perfect information in Phase 2: both hands are known to the engine.

    private static func hardPhase2Minimax(legal: [Card], state: GameState) -> Card {
        guard !legal.isEmpty else { return Card(suit: .spades, rank: .two) }
        var bestCard  = legal[0]
        var bestScore = Int.min
        let alpha     = Int.min
        let beta      = Int.max

        for card in legal {
            var aiHand = state.aiHand
            aiHand.removeAll { $0.id == card.id }

            let score: Int
            if let leadPlayed = state.leadCard {
                // AI is following — resolve this trick immediately
                let winner = RuleEngine.winner(
                    leadCard: leadPlayed.card,
                    followCard: card,
                    trump: state.trumpSuit,
                    leader: leadPlayed.player
                )
                let playerTricks = state.playerPhase2Tricks + (winner == .human ? 1 : 0)
                let aiTricks     = state.aiPhase2Tricks     + (winner == .ai    ? 1 : 0)
                score = minimax(
                    aiHand: aiHand,
                    playerHand: state.playerHand,
                    leader: winner,
                    aiTricks: aiTricks,
                    playerTricks: playerTricks,
                    trump: state.trumpSuit,
                    alpha: alpha, beta: beta,
                    depth: 0, maxDepth: 10
                )
            } else {
                // AI is leading
                score = minimaxFollowHuman(
                    aiHand: aiHand,
                    playerHand: state.playerHand,
                    aiLeadCard: card,
                    aiTricks: state.aiPhase2Tricks,
                    playerTricks: state.playerPhase2Tricks,
                    trump: state.trumpSuit,
                    alpha: alpha, beta: beta,
                    depth: 0, maxDepth: 10
                )
            }

            if score > bestScore {
                bestScore = bestCard == legal[0] ? score : bestScore
                bestScore = score
                bestCard  = card
            }
        }
        return bestCard
    }

    /// Minimax: AI is leading, enumerate human's legal responses
    private static func minimaxFollowHuman(aiHand: [Card], playerHand: [Card],
                                           aiLeadCard: Card,
                                           aiTricks: Int, playerTricks: Int,
                                           trump: Suit,
                                           alpha: Int, beta: Int,
                                           depth: Int, maxDepth: Int) -> Int {
        let humanLegal = RuleEngine.legalCards(from: playerHand, ledSuit: aiLeadCard.suit,
                                               trump: trump)
        var localAlpha = alpha
        var minVal = Int.max

        for hCard in humanLegal {
            var pHand = playerHand
            pHand.removeAll { $0.id == hCard.id }

            let winner = RuleEngine.winner(
                leadCard: aiLeadCard, followCard: hCard,
                trump: trump, leader: .ai
            )
            let newAITricks  = aiTricks     + (winner == .ai    ? 1 : 0)
            let newPlyTricks = playerTricks + (winner == .human ? 1 : 0)

            let val = minimax(
                aiHand: aiHand, playerHand: pHand,
                leader: winner,
                aiTricks: newAITricks, playerTricks: newPlyTricks,
                trump: trump,
                alpha: localAlpha, beta: beta,
                depth: depth + 1, maxDepth: maxDepth
            )
            minVal = min(minVal, val)
            let newBeta = min(beta, val)
            if newBeta <= localAlpha { break }  // alpha cut
        }
        return minVal == Int.max ? aiTricks - playerTricks : minVal
    }

    /// Core minimax — called after a trick is completed.
    private static func minimax(aiHand: [Card], playerHand: [Card],
                                leader: Player,
                                aiTricks: Int, playerTricks: Int,
                                trump: Suit,
                                alpha: Int, beta: Int,
                                depth: Int, maxDepth: Int) -> Int {
        // Terminal: no cards left
        if aiHand.isEmpty || playerHand.isEmpty {
            return aiTricks - playerTricks
        }
        // Depth limit: use static evaluation
        if depth >= maxDepth {
            return staticEval(aiHand: aiHand, playerHand: playerHand,
                              aiTricks: aiTricks, playerTricks: playerTricks, trump: trump)
        }

        if leader == .ai {
            // Maximising player
            var localAlpha = alpha
            var maxVal = Int.min
            let legalAI = aiHand  // leading: all cards legal

            for card in legalAI {
                var aHand = aiHand
                aHand.removeAll { $0.id == card.id }
                let val = minimaxFollowHuman(
                    aiHand: aHand, playerHand: playerHand,
                    aiLeadCard: card,
                    aiTricks: aiTricks, playerTricks: playerTricks,
                    trump: trump,
                    alpha: localAlpha, beta: beta,
                    depth: depth + 1, maxDepth: maxDepth
                )
                maxVal = max(maxVal, val)
                localAlpha = max(localAlpha, val)
                if localAlpha >= beta { break }  // beta cut
            }
            return maxVal == Int.min ? aiTricks - playerTricks : maxVal

        } else {
            // Human leading — minimising
            var localBeta = beta
            var minVal = Int.max
            let legalHuman = playerHand  // leading: all legal

            for hCard in legalHuman {
                var pHand = playerHand
                pHand.removeAll { $0.id == hCard.id }

                // Enumerate AI's legal follow cards
                let aiLegal = RuleEngine.legalCards(from: aiHand, ledSuit: hCard.suit,
                                                    trump: trump)
                var maxFollowVal = Int.min
                var localAlpha2 = alpha

                for aCard in aiLegal {
                    var aHand = aiHand
                    aHand.removeAll { $0.id == aCard.id }
                    let winner = RuleEngine.winner(
                        leadCard: hCard, followCard: aCard,
                        trump: trump, leader: .human
                    )
                    let newAIT = aiTricks     + (winner == .ai    ? 1 : 0)
                    let newPT  = playerTricks + (winner == .human ? 1 : 0)
                    let val = minimax(
                        aiHand: aHand, playerHand: pHand,
                        leader: winner,
                        aiTricks: newAIT, playerTricks: newPT,
                        trump: trump,
                        alpha: localAlpha2, beta: localBeta,
                        depth: depth + 2, maxDepth: maxDepth
                    )
                    maxFollowVal = max(maxFollowVal, val)
                    localAlpha2  = max(localAlpha2, val)
                    if localAlpha2 >= localBeta { break }
                }
                let val2 = maxFollowVal == Int.min ? aiTricks - playerTricks : maxFollowVal
                minVal    = min(minVal, val2)
                localBeta = min(localBeta, val2)
                if alpha >= localBeta { break }
            }
            return minVal == Int.max ? aiTricks - playerTricks : minVal
        }
    }

    /// Static evaluation when depth limit reached.
    private static func staticEval(aiHand: [Card], playerHand: [Card],
                                   aiTricks: Int, playerTricks: Int,
                                   trump: Suit) -> Int {
        let aiStrength = handStrength(aiHand, trump: trump)
        let plStrength = handStrength(playerHand, trump: trump)
        let bonus = aiStrength > plStrength ? 1 : (aiStrength < plStrength ? -1 : 0)
        return (aiTricks - playerTricks) + bonus
    }

    private static func handStrength(_ hand: [Card], trump: Suit) -> Int {
        hand.reduce(0) { total, card in
            let base  = card.rank.pointValue
            let extra = card.suit == trump ? 2 : 0
            return total + base + extra
        }
    }
}
