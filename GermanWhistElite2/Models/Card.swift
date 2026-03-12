import Foundation

// MARK: - Suit
enum Suit: String, CaseIterable, Codable, Hashable, Sendable {
    case spades   = "spades"
    case hearts   = "hearts"
    case diamonds = "diamonds"
    case clubs    = "clubs"

    var symbol: String {
        switch self {
        case .spades:   return "♠"
        case .hearts:   return "♥"
        case .diamonds: return "♦"
        case .clubs:    return "♣"
        }
    }

    var isRed: Bool { self == .hearts || self == .diamonds }

    var displayName: String { rawValue.capitalized }
}

// MARK: - Rank
enum Rank: Int, CaseIterable, Codable, Comparable, Hashable, Sendable {
    case two = 2, three, four, five, six, seven, eight, nine, ten
    case jack = 11, queen = 12, king = 13, ace = 14

    static func < (lhs: Rank, rhs: Rank) -> Bool { lhs.rawValue < rhs.rawValue }

    var symbol: String {
        switch self {
        case .jack:  return "J"
        case .queen: return "Q"
        case .king:  return "K"
        case .ace:   return "A"
        default:     return "\(rawValue)"
        }
    }

    /// Heuristic point value for AI decision-making
    var pointValue: Int {
        switch self {
        case .two, .three, .four, .five, .six: return 0
        case .seven, .eight, .nine:            return 1
        case .ten:                             return 2
        case .jack:                            return 3
        case .queen:                           return 4
        case .king:                            return 5
        case .ace:                             return 6
        }
    }

    var isHonour: Bool { rawValue >= Rank.jack.rawValue }
}

// MARK: - Card
struct Card: Identifiable, Equatable, Codable, Hashable, Sendable {
    let id: UUID
    let suit: Suit
    let rank: Rank

    init(suit: Suit, rank: Rank) {
        self.id   = UUID()
        self.suit = suit
        self.rank = rank
    }

    var displayName: String { "\(rank.symbol)\(suit.symbol)" }

    /// Returns true if this card beats `other` given the led suit and trump suit
    func beats(_ other: Card, trump: Suit, ledSuit: Suit) -> Bool {
        // Same suit: higher rank wins
        if suit == other.suit { return rank > other.rank }
        // This card is trump, other is not: this wins
        if suit == trump && other.suit != trump { return true }
        // Other is trump, this is not: other wins (this doesn't beat it)
        return false
    }
}

// MARK: - Deck
struct Deck {
    static func standard() -> [Card] {
        var cards: [Card] = []
        for suit in Suit.allCases {
            for rank in Rank.allCases {
                cards.append(Card(suit: suit, rank: rank))
            }
        }
        return cards
    }

    static func shuffled() -> [Card] {
        var deck = standard()
        deck.shuffle()
        return deck
    }
}
