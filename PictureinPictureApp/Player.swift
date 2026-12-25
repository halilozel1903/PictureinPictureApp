import AVKit
import Observation

/// Plays a video in an `AVPlayerLayer` and moves it into the floating window of Picture in Picture.
@MainActor
@Observable
final class Player: NSObject {
    private(set) var isPlaying = false
    /// False until the video is ready, and always false on devices without Picture in Picture.
    private(set) var canStartPictureInPicture = false
    private(set) var isPictureInPictureActive = false
    private(set) var error: String?

    @ObservationIgnored let player: AVPlayer
    @ObservationIgnored private var controller: AVPictureInPictureController?
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []

    init(url: URL) {
        player = AVPlayer(url: url)
        super.init()
        // Without the playback category the video stops when the app goes to the background.
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .moviePlayback)
        observations.append(player.observe(\.timeControlStatus) { [weak self] player, _ in
            let isPlaying = player.timeControlStatus != .paused
            Task { @MainActor in self?.isPlaying = isPlaying }
        })
        if let item = player.currentItem {
            observations.append(item.observe(\.status) { [weak self] item, _ in
                guard item.status == .failed else { return }
                let message = item.error?.localizedDescription ?? "The video could not be loaded."
                Task { @MainActor in self?.error = message }
            })
        }
    }

    /// Connects Picture in Picture to the layer that shows the video.
    func attach(to layer: AVPlayerLayer) {
        layer.player = player
        guard AVPictureInPictureController.isPictureInPictureSupported() else { return }
        let controller = AVPictureInPictureController(playerLayer: layer)
        controller?.delegate = self
        // Swiping to the Home Screen starts it too.
        controller?.canStartPictureInPictureAutomaticallyFromInline = true
        if let controller {
            observations.append(controller.observe(\.isPictureInPicturePossible, options: [.initial, .new]) {
                [weak self] _, change in
                let isPossible = change.newValue ?? false
                Task { @MainActor in self?.canStartPictureInPicture = isPossible }
            })
        }
        self.controller = controller
    }

    func togglePlayback() {
        if isPlaying { player.pause() } else { player.play() }
    }

    func togglePictureInPicture() {
        guard let controller else { return }
        if controller.isPictureInPictureActive {
            controller.stopPictureInPicture()
        } else {
            controller.startPictureInPicture()
        }
    }
}

extension Player: @preconcurrency AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerDidStartPictureInPicture(_ controller: AVPictureInPictureController) {
        isPictureInPictureActive = true
    }

    func pictureInPictureControllerDidStopPictureInPicture(_ controller: AVPictureInPictureController) {
        isPictureInPictureActive = false
    }

    func pictureInPictureController(
        _ controller: AVPictureInPictureController,
        failedToStartPictureInPictureWithError error: any Error
    ) {
        self.error = error.localizedDescription
    }

    /// The video never left its screen, so there is nothing to bring back.
    func pictureInPictureController(
        _ controller: AVPictureInPictureController,
        restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void
    ) {
        completionHandler(true)
    }
}
