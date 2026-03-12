import CoreHaptics
import UIKit

@MainActor
final class HapticManager {
    static let shared = HapticManager()
    private var engine: CHHapticEngine?

    private init() { prepare() }

    func prepare() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
        } catch { print("Haptics init failed: \(error)") }
    }

    func playCardPlay() {
        play(intensity: 0.6, sharpness: 0.7, duration: 0.12)
    }

    func playSelect() {
        play(intensity: 0.35, sharpness: 0.8, duration: 0.08)
    }

    func playPhaseChange() {
        playPattern([
            (0.0, 0.9, 0.5),
            (0.15, 0.7, 0.4),
            (0.30, 0.5, 0.3)
        ])
    }

    func playGameEnd() {
        playPattern([
            (0.0,  1.0, 0.6),
            (0.1,  0.8, 0.5),
            (0.2,  1.0, 0.8),
            (0.35, 0.6, 0.4)
        ])
    }

    func playWin() {
        playPattern([
            (0.0, 1.0, 0.9),
            (0.08, 0.7, 0.6),
            (0.16, 1.0, 0.9)
        ])
    }

    // MARK: - Private helpers
    private func play(intensity: Float, sharpness: Float, duration: TimeInterval) {
        guard let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            fallbackVibrate()
            return
        }
        let params: [CHHapticEventParameter] = [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
        ]
        let event = CHHapticEvent(eventType: .hapticTransient, parameters: params, relativeTime: 0)
        do {
            let pattern = try CHHapticPattern(events: [event], parameters: [])
            let player  = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {}
    }

    private func playPattern(_ steps: [(TimeInterval, Float, Float)]) {
        guard let engine, CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        let events: [CHHapticEvent] = steps.map { (time, intensity, sharpness) in
            CHHapticEvent(eventType: .hapticTransient, parameters: [
                CHHapticEventParameter(parameterID: .hapticIntensity, value: intensity),
                CHHapticEventParameter(parameterID: .hapticSharpness, value: sharpness)
            ], relativeTime: time)
        }
        do {
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player  = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {}
    }

    private func fallbackVibrate() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }
}
