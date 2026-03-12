import Foundation
import SwiftData

@Model
final class GameSession {
    var date:          Date
    var difficulty:    String
    var playerScore:   Int
    var aiScore:       Int
    var won:           Bool
    var phase2Tricks:  Int     // player's phase-2 tricks in deciding hand
    var duration:      TimeInterval

    init(date: Date, difficulty: String, playerScore: Int,
         aiScore: Int, won: Bool, phase2Tricks: Int, duration: TimeInterval) {
        self.date          = date
        self.difficulty    = difficulty
        self.playerScore   = playerScore
        self.aiScore       = aiScore
        self.won           = won
        self.phase2Tricks  = phase2Tricks
        self.duration      = duration
    }
}
