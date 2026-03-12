import SwiftUI

enum AC {
    static let dealSpring   = Animation.spring(response: 0.5, dampingFraction: 0.72)
    static let playSpring   = Animation.spring(response: 0.38, dampingFraction: 0.76)
    static let flipSpring   = Animation.spring(response: 0.55, dampingFraction: 0.68)
    static let snapSpring   = Animation.spring(response: 0.28, dampingFraction: 0.80)
    static let winPop       = Animation.spring(response: 0.45, dampingFraction: 0.60)
    static let quickEase    = Animation.easeOut(duration: 0.22)
    static let gentleEase   = Animation.easeInOut(duration: 0.4)
    static let cardStagger: Double = 0.06
}
