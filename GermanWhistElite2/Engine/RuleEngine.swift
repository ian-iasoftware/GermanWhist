import Foundation

/// Pure rule-validation functions — no side effects.
struct RuleEngine {

    // MARK: Legal cards

    /// Returns the subset of `hand` that may legally be played.
    /// - If no card has been led yet (player is leading), any card is legal.
    /// - Otherwise the player must follow suit if they have any card of the led suit.
    static func legalCards(from hand: [Card], ledSuit: Suit?, trump: Suit) -> [Card] {
        guard let led = ledSuit else { return hand }   // leading: any card
        let suitMatch = hand.filter { $0.suit == led }
        return suitMatch.isEmpty ? hand : suitMatch    // must follow if possible
    }

    // MARK: Trick winner

    /// Determines which player wins a completed trick.
    /// - Parameter leadCard: The card played by the leader.
    /// - Parameter followCard: The card played by the follower.
    /// - Parameter trump: The trump suit for this hand.
    /// - Parameter leader: The player who led.
    /// - Returns: The winning player.
    static func winner(leadCard: Card, followCard: Card, trump: Suit, leader: Player) -> Player {
        let follower: Player = leader == .human ? .ai : .human
        // Determine if the follow card beats the lead card
        if followCard.beats(leadCard, trump: trump, ledSuit: leadCard.suit) {
            return follower
        } else {
            return leader
        }
    }

    // MARK: Hand comparisons

    /// True if the card can beat the current best card on the table.
    static func canBeat(_ candidate: Card, current: Card, trump: Suit, ledSuit: Suit) -> Bool {
        candidate.beats(current, trump: trump, ledSuit: ledSuit)
    }

    /// Highest card from hand that can beat `target`; nil if none.
    static func highestBeating(_ target: Card, in hand: [Card], trump: Suit, ledSuit: Suit) -> Card? {
        hand.filter { canBeat($0, current: target, trump: trump, ledSuit: ledSuit) }
            .max { $0.rank < $1.rank }
    }

    /// Lowest card that can beat `target`; nil if none.
    static func lowestBeating(_ target: Card, in hand: [Card], trump: Suit, ledSuit: Suit) -> Card? {
        hand.filter { canBeat($0, current: target, trump: trump, ledSuit: ledSuit) }
            .min { $0.rank < $1.rank }
    }
}
