import Foundation

// MARK: - Supporting types

enum GamePhase: Equatable, Codable, Sendable {
    case phase1   // Stock phase — first 13 tricks; winner/loser draw from stock
    case phase2   // Scoring phase — final 13 tricks; only these count
    case handOver // Hand complete, tallying score
    case matchOver
}

enum Player: String, Codable, Equatable, Sendable {
    case human, ai
}

struct PlayedCard: Equatable, Codable, Sendable {
    let player: Player
    let card:   Card
}

// MARK: - GameState
struct GameState: Equatable, Codable, Sendable {

    // ── Setup ──────────────────────────────────────────────────────────────
    var trumpSuit: Suit
    var dealerIsAI: Bool            // AI is dealer; human (non-dealer) leads first
    var phase: GamePhase = .phase1
    var difficulty: Difficulty

    // ── Hands ──────────────────────────────────────────────────────────────
    var playerHand: [Card] = []
    var aiHand:     [Card] = []

    // ── Stock ──────────────────────────────────────────────────────────────
    // stock[last] is the face-up card (visible to both). When stock is empty, phase2 begins.
    var stock: [Card] = []

    var faceUpCard: Card? { stock.last }
    var stockFaceDownCount: Int { max(0, stock.count - 1) }

    // ── Current trick ──────────────────────────────────────────────────────
    var currentTrickCards: [PlayedCard] = []   // 0 or 1 cards so far
    var currentLeader: Player = .human         // who leads this trick
    var isPlayerTurn: Bool = true              // whose turn to act right now

    var leadCard: PlayedCard? { currentTrickCards.first }
    var followCard: PlayedCard? { currentTrickCards.count > 1 ? currentTrickCards[1] : nil }

    // ── Counters ───────────────────────────────────────────────────────────
    var phase1TricksPlayed: Int = 0
    var playerPhase2Tricks: Int = 0
    var aiPhase2Tricks:     Int = 0
    var phase2TricksPlayed: Int { playerPhase2Tricks + aiPhase2Tricks }

    // ── Match scores ───────────────────────────────────────────────────────
    var playerMatchScore: Int = 0
    var aiMatchScore:     Int = 0

    // ── UI helpers ─────────────────────────────────────────────────────────
    var lastTrickWinner: Player? = nil
    var lastWonCardInfo: String? = nil  // "Won: A♠" shown briefly
    var message: String = ""

    // ── Computed ───────────────────────────────────────────────────────────
    var isPhase1: Bool { phase == .phase1 }
    var isPhase2: Bool { phase == .phase2 }
    var playerLeads: Bool { currentLeader == .human }

    var legalPlayerCards: [Card] {
        RuleEngine.legalCards(from: playerHand, ledSuit: leadCard?.card.suit, trump: trumpSuit)
    }
}

// MARK: - Factory
extension GameState {
    static func newGame(difficulty: Difficulty) -> GameState {
        var deck = Deck.shuffled()

        // Deal 13 to player and 13 to AI
        let playerHand = Array(deck[0..<13])
        let aiHand     = Array(deck[13..<26])
        let stockCards = Array(deck[26...])  // 26 cards; last = face-up

        let trumpSuit = stockCards.last!.suit
        let dealerIsAI = Bool.random()

        var state = GameState(trumpSuit: trumpSuit, dealerIsAI: dealerIsAI, difficulty: difficulty)
        state.playerHand = playerHand.sorted { $0.suit.rawValue < $1.suit.rawValue || ($0.suit == $1.suit && $0.rank < $1.rank) }
        state.aiHand     = aiHand
        state.stock      = stockCards  // stockCards.last is face-up

        // Non-dealer leads: if dealer is AI, human leads; else AI leads
        state.currentLeader = dealerIsAI ? .human : .ai
        state.isPlayerTurn  = dealerIsAI ? true   : false
        state.message = dealerIsAI
            ? "You lead first (AI dealt)"
            : "AI leads first (you dealt)"
        return state
    }
}
