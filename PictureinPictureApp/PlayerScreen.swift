import AVKit
import SwiftUI

struct PlayerScreen: View {
    // Tears of Steel, (CC) Blender Foundation, mango.blender.org
    @State private var player = Player(
        url: URL(string: "https://storage.googleapis.com/shaka-demo-assets/tos/hls.m3u8")!
    )

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                PlayerLayerView(player: player)
                    .aspectRatio(16 / 9, contentMode: .fit)
                    .background(.black)
                    .clipShape(.rect(cornerRadius: 16))
                HStack {
                    Button(
                        player.isPlaying ? "Pause" : "Play",
                        systemImage: player.isPlaying ? "pause.fill" : "play.fill",
                        action: player.togglePlayback
                    )
                    .buttonStyle(.borderedProminent)
                    Button(
                        player.isPictureInPictureActive ? "Back to the app" : "Picture in Picture",
                        systemImage: player.isPictureInPictureActive ? "pip.exit" : "pip.enter",
                        action: player.togglePictureInPicture
                    )
                    .buttonStyle(.bordered)
                    .disabled(!player.canStartPictureInPicture)
                }
                .controlSize(.large)
                if let error = player.error {
                    Text(error).foregroundStyle(.red)
                }
                Text("Tears of Steel").font(.title2.bold())
                Text("Start Picture in Picture, or play the video and go to the Home Screen. The video goes on in a small window.")
                    .foregroundStyle(.secondary)
                if !AVPictureInPictureController.isPictureInPictureSupported() {
                    Text("This device does not support Picture in Picture.")
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Picture in Picture")
        }
    }
}

/// A view whose layer is an `AVPlayerLayer`.
private struct PlayerLayerView: UIViewRepresentable {
    let player: Player

    final class View: UIView {
        override static var layerClass: AnyClass { AVPlayerLayer.self }
    }

    func makeUIView(context: Context) -> View {
        let view = View()
        if let layer = view.layer as? AVPlayerLayer { player.attach(to: layer) }
        return view
    }

    func updateUIView(_ view: View, context: Context) {}
}

#Preview {
    PlayerScreen()
}
