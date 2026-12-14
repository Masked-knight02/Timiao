import AVFoundation
import Foundation

enum AudioType {
    case complete
    case catUp
    case catDown
    case defaultButtonDown
    case defaultButtonUp
    case addOrLessNumber
    case volumeTest
}

/// Memory-efficient audio engine: streams WAV files on demand and releases AVAudioPlayer
/// instances immediately upon playback completion so idle RAM stays near zero.
@MainActor
final class AudioSystem: NSObject, AVAudioPlayerDelegate {
    static let shared = AudioSystem()

    private var volume: Int = 100
    private var audioURLs: [String: URL] = [:]
    private var completePlayer: AVAudioPlayer?
    private var activeOneShotPlayers: [AVAudioPlayer] = []
    private var cachedCompleteDuration: TimeInterval = 7.0

    var completeAudioLength: TimeInterval {
        cachedCompleteDuration
    }

    private override init() {
        super.init()
        indexAudioURLs()
    }

    private func indexAudioURLs() {
        let names = [
            "AddOrLessNumber",
            "CatDown-01", "CatDown-02", "CatDown-03",
            "CatUp-01", "CatUp-02", "CatUp-03",
            "Complete",
            "DefaultButtonDown",
            "DefaultButtonUp",
            "VolumeTest"
        ]

        for name in names {
            if let url = ResourceLoader.shared.url(for: "Audio/\(name).wav") {
                audioURLs[name] = url
            }
        }
    }

    func setVolume(_ newVolume: Int) {
        volume = max(0, min(100, newVolume))
        completePlayer?.volume = Float(volume) / 100.0
    }

    func play(_ type: AudioType) {
        guard volume > 0 else { return }
        let gain = Float(volume) / 100.0

        switch type {
        case .complete:
            stop(.complete)
            guard let url = audioURLs["Complete"],
                  let player = try? AVAudioPlayer(contentsOf: url) else { return }
            player.delegate = self
            player.volume = gain
            if player.duration > 0 {
                cachedCompleteDuration = player.duration
            }
            completePlayer = player
            player.play()

        case .catUp:
            playOneShot(named: "CatUp-0\(Int.random(in: 1...3))", volume: gain)

        case .catDown:
            playOneShot(named: "CatDown-0\(Int.random(in: 1...3))", volume: gain)

        case .defaultButtonDown:
            playOneShot(named: "DefaultButtonDown", volume: gain)

        case .defaultButtonUp:
            playOneShot(named: "DefaultButtonUp", volume: gain)

        case .addOrLessNumber:
            playOneShot(named: "AddOrLessNumber", volume: gain)

        case .volumeTest:
            playOneShot(named: "VolumeTest", volume: gain)
        }
    }

    func stop(_ type: AudioType) {
        if type == .complete {
            completePlayer?.stop()
            completePlayer = nil
        }
    }

    func releaseIdlePlayers() {
        activeOneShotPlayers.removeAll { !$0.isPlaying }
        if let player = completePlayer, !player.isPlaying {
            completePlayer = nil
        }
    }

    private func playOneShot(named name: String, volume gain: Float) {
        activeOneShotPlayers.removeAll { !$0.isPlaying }
        guard let url = audioURLs[name],
              let player = try? AVAudioPlayer(contentsOf: url) else {
            return
        }
        player.delegate = self
        player.volume = gain
        player.play()
        activeOneShotPlayers.append(player)
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self, weak player] in
            guard let self, let player else { return }
            if self.completePlayer === player {
                self.completePlayer = nil
            }
            self.activeOneShotPlayers.removeAll { $0 === player || !$0.isPlaying }
        }
    }
}
