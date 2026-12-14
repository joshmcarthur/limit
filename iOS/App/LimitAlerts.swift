import AVFoundation
import UIKit

/// The alert for a drop in the limit: a short chime, a buzz, or both. The chime lowers other audio for its
/// length and then gives it back. A buzz is only felt while Limit is on screen; iOS gives no haptics to a
/// background app.
@MainActor
final class LimitAlerts: NSObject, AVAudioPlayerDelegate {
    private let player: AVAudioPlayer?
    private let haptics = UINotificationFeedbackGenerator()

    override init() {
        player = Bundle.main.url(forResource: "Chime", withExtension: "caf").flatMap { try? AVAudioPlayer(contentsOf: $0) }
        super.init()
        player?.delegate = self
        player?.prepareToPlay()
    }

    func play(chime: Bool, haptic: Bool) {
        if chime { playChime() }
        if haptic { haptics.notificationOccurred(.warning) }
    }

    private func playChime() {
        guard let player else { return }
        let session = AVAudioSession.sharedInstance()
        // `.playback` so the chime is heard in the background and isn't muted by the silent switch: the
        // driver turned it on, so it should sound.
        try? session.setCategory(.playback, mode: .default, options: [.duckOthers])
        try? session.setActive(true)
        player.currentTime = 0
        player.play()
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
    }
}
