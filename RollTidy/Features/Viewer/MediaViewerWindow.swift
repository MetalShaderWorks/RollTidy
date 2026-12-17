import AVKit
import SwiftUI

/// Dedicated window view for inspecting a full-resolution photo or playing a video.
struct MediaViewerWindow: View {
    let item: PhotoAssetItem

    @Environment(\.dismiss) private var dismiss
    @State private var fullImage: NSImage?
    @State private var player: AVPlayer?
    @State private var isLoading = true
    @State private var failedToLoad = false

    private var windowTitle: String {
        if let creationDate = item.creationDate {
            return creationDate.formatted(date: .abbreviated, time: .shortened)
        }
        return item.isVideo ? "Video" : "Photo"
    }

    var body: some View {
        ZStack {
            Color.black
                .ignoresSafeArea()

            if isLoading {
                ProgressView("Loading...")
                    .tint(.white)
                    .foregroundStyle(.white)
            } else if item.isVideo, let player {
                NativeVideoPlayerView(player: player)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let fullImage {
                Image(nsImage: fullImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView(
                    "Unable to Load Media",
                    systemImage: "exclamationmark.triangle"
                )
                .foregroundStyle(.white)
                .preferredColorScheme(.dark)
            }
        }
        .frame(minWidth: 480, minHeight: 360)
        .navigationTitle(windowTitle)
        .onKeyPress(.escape) {
            closeWindow()
            return .handled
        }
        .background {
            Button("Close") {
                closeWindow()
            }
            .keyboardShortcut(.cancelAction)
            .opacity(0)
            .allowsHitTesting(false)
        }
        .task(id: item.id) {
            await loadMedia()
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
    }

    @MainActor
    private func closeWindow() {
        player?.pause()
        player = nil
        dismiss()
    }

    @MainActor
    private func loadMedia() async {
        isLoading = true
        failedToLoad = false
        fullImage = nil
        player?.pause()
        player = nil

        if item.isVideo {
            let playerItem = await MediaPreviewLoader.loadPlayerItem(for: item.localIdentifier)
            guard !Task.isCancelled else { return }
            if let playerItem {
                let avPlayer = AVPlayer(playerItem: playerItem)
                player = avPlayer
                avPlayer.play()
            } else {
                failedToLoad = true
            }
        } else {
            let image = await MediaPreviewLoader.loadFullImage(for: item.localIdentifier)
            guard !Task.isCancelled else { return }
            if let image {
                fullImage = image
            } else {
                failedToLoad = true
            }
        }

        isLoading = false
    }
}

private struct NativeVideoPlayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = .inline
        view.showsFullScreenToggleButton = true
        view.player = player
        return view
    }

    func updateNSView(_ nsView: AVPlayerView, context: Context) {
        if nsView.player !== player {
            nsView.player = player
        }
    }
}
