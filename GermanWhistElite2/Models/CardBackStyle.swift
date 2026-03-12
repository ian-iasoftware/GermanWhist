import Foundation

enum CardBackStyle: String, CaseIterable, Codable {
    case classic = "Classic"
    case royal = "Royal"
    case geometric = "Geometric"
    case elegant = "Elegant"
    case modern = "Modern"
    case vintage = "Vintage"
    
    var displayName: String { rawValue }
}
