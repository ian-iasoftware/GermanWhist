import Foundation

@Observable
class UserPreferences {
    static let shared = UserPreferences()
    
    private let cardBackStyleKey = "cardBackStyle"
    
    var cardBackStyle: CardBackStyle {
        get {
            if let rawValue = UserDefaults.standard.string(forKey: cardBackStyleKey),
               let style = CardBackStyle(rawValue: rawValue) {
                return style
            }
            return .classic
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: cardBackStyleKey)
        }
    }
    
    private init() {}
}
