import SwiftUI
import AVKit

struct IPTVPlayerView: View {
    let channel: IPTVChannel
    @Environment(\.presentationMode) var presentationMode
    @State private var player: AVPlayer?
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if let player = player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
                    .onAppear {
                        player.play()
                    }
                    .onDisappear {
                        player.pause()
                    }
            } else {
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: Theme.cyberCyan))
                        .scaleEffect(1.5)
                    Text("Loading Stream...")
                        .foregroundColor(.gray)
                        .padding(.top)
                }
            }
            
            // Custom close button overlay at the bottom to avoid overlapping native controls
            VStack {
                Spacer()
                Button(action: {
                    player?.pause()
                    presentationMode.wrappedValue.dismiss()
                }) {
                    HStack {
                        Image(systemName: "xmark.circle.fill")
                        Text("Close Stream")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.red.opacity(0.85))
                    .clipShape(Capsule())
                    .shadow(radius: 5)
                }
                .padding(.bottom, 60)
            }
        }
        .onAppear {
            setupPlayer()
        }
    }
    
    private func setupPlayer() {
        // AVPlayer handles the stream. If the server sends a valid video Content-Type,
        // AVPlayer will play it correctly regardless of whether the URL ends in .mp4, .ts, or .png.
        let asset = AVURLAsset(url: channel.streamURL)
        let playerItem = AVPlayerItem(asset: asset)
        self.player = AVPlayer(playerItem: playerItem)
    }
}
