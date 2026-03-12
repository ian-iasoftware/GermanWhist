import Foundation

extension Card: CustomStringConvertible {
    var description: String { displayName }
}

extension Array where Element == Card {
    /// Returns cards of a given suit
    func of(suit: Suit) -> [Card] { filter { $0.suit == suit } }

    /// Highest card in the array, nil if empty
    var highest: Card? { max { $0.rank < $1.rank } }

    /// Lowest card in the array, nil if empty
    var lowest: Card? { min { $0.rank < $1.rank } }

    /// Returns true if the array contains a trump card
    func hasTrump(_ trump: Suit) -> Bool { contains { $0.suit == trump } }

    /// All trump cards, sorted descending
    func trumps(_ trump: Suit) -> [Card] {
        filter { $0.suit == trump }.sorted { $0.rank > $1.rank }
    }
}

extension Suit {
    /// Returns all ranks held in a given hand for this suit
    func ranks(in hand: [Card]) -> [Rank] {
        hand.filter { $0.suit == self }.map(\.rank).sorted(by: >)
    }
}
