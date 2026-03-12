import Foundation

enum Difficulty: String, CaseIterable, Codable, Sendable, Identifiable {
    case easy   = "Easy"
    case medium = "Medium"
    case hard   = "Hard"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .easy:   return "Luck-based — relaxed play"
        case .medium: return "Heuristic — solid opponent"
        case .hard:   return "Minimax — ruthless engine"
        }
    }

    var aiThinkDelay: Double {
        switch self {
        case .easy:   return 0.8
        case .medium: return 1.0
        case .hard:   return 1.2
        }
    }
}
