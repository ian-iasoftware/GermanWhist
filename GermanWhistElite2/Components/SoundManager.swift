import AVFoundation
import Foundation

// MARK: - Game sounds
enum GameSound: String {
    case cardPlay   = "card_play"
    case shuffle    = "card_shuffle"
    case trumpReveal = "trump_reveal"
    case win        = "win_chime"
    case lose       = "lose_tone"
    case stockDraw  = "stock_draw"
    case phaseChange = "phase_change"
    case bgMusic    = "bg_music"

    var fileExtension: String { "mp3" }
}

// MARK: - Sound Manager
// Drop audio files named exactly as GameSound.rawValue (e.g. "card_play.mp3")
// into the GermanWhistElite/Resources/ folder and add them to the Xcode target.
@MainActor
final class SoundManager {
    static let shared = SoundManager()

    private var players:     [String: AVAudioPlayer] = [:]
    private var bgPlayer:    AVAudioPlayer?
    private var isMuted:     Bool = false

    private init() {
        configureAudioSession()
        preloadSounds()
    }

    // MARK: - Playback

    func play(_ sound: GameSound) {
        guard !isMuted else { return }
        // Background music loops separately
        if sound == .bgMusic {
            playBGMusic()
            return
        }
        if let player = players[sound.rawValue] {
            if player.isPlaying { player.currentTime = 0 } else { player.play() }
        }
        // If file is missing, silently skip — game is fully playable without audio
    }

    func stopBGMusic() { bgPlayer?.stop() }
    func toggleMute()  { isMuted.toggle(); if isMuted { bgPlayer?.pause() } else { bgPlayer?.play() } }
    var muted: Bool    { isMuted }

    // MARK: - Private

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {}
    }

    private func preloadSounds() {
        let sounds: [GameSound] = [.cardPlay, .shuffle, .trumpReveal, .win, .lose, .stockDraw]
        for sound in sounds {
            guard let url = Bundle.main.url(forResource: sound.rawValue,
                                            withExtension: sound.fileExtension) else { continue }
            if let player = try? AVAudioPlayer(contentsOf: url) {
                player.prepareToPlay()
                players[sound.rawValue] = player
            }
        }
    }

    private func playBGMusic() {
        guard bgPlayer == nil || !(bgPlayer?.isPlaying ?? false) else { return }
        guard let url = Bundle.main.url(forResource: GameSound.bgMusic.rawValue,
                                        withExtension: GameSound.bgMusic.fileExtension) else { return }
        bgPlayer = try? AVAudioPlayer(contentsOf: url)
        bgPlayer?.numberOfLoops = -1
        bgPlayer?.volume = 0.25
        bgPlayer?.play()
    }
}
