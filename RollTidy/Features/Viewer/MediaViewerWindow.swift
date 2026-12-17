import AVKit
import SwiftUI

/// Dedicated window view for inspecting a full-resolution photo or playing a video.
struct MediaViewerWindow: View {
    let item: PhotoAssetItem

    @Environment(\.dismiss) private var dismiss
    @State private var fullImage: NSImage?
    @State private var player: AVPlayer?
    @State private var metadata: MediaViewerMetadata?
    @State private var isLoading = true
    @State private var failedToLoad = false

    private var windowTitle: String {
        if let creationDate = metadata?.creationDate ?? item.creationDate {
            return creationDate.formatted(date: .abbreviated, time: .shortened)
        }
        return item.isVideo ? "Video" : "Photo"
    }

    private var formattedDateText: String {
        if let creationDate = metadata?.creationDate ?? item.creationDate {
            return creationDate.formatted(date: .long, time: .shortened)
        }
        return "Unknown Date"
    }

    private var originText: String {
        metadata?.originText ?? "Origin: ..."
    }

    private var originIconName: String {
        if originText.contains("iPhone") {
            return "iphone"
        }
        if originText == "Origin: Internet" {
            return "globe"
        }
        return "camera"
    }

    var body: some View {
        VStack(spacing: 0) {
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
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            infoBar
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
        metadata = nil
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
            metadata = await MediaPreviewLoader.loadMetadata(
                for: item.localIdentifier,
                videoAsset: playerItem?.asset
            )
            guard !Task.isCancelled else { return }
        } else {
            async let loadedMetadata = MediaPreviewLoader.loadMetadata(for: item.localIdentifier)
            let image = await MediaPreviewLoader.loadFullImage(for: item.localIdentifier)
            guard !Task.isCancelled else { return }
            if let image {
                fullImage = image
            } else {
                failedToLoad = true
            }
            metadata = await loadedMetadata
        }

        isLoading = false
    }

    private var infoBar: some View {
        HStack(spacing: 16) {
            Label(formattedDateText, systemImage: "calendar")
                .font(.callout)
                .foregroundStyle(.primary)

            Divider()
                .frame(height: 14)

            Label(metadata?.locationText ?? "No Location", systemImage: "mappin.and.ellipse")
                .font(.callout)
                .foregroundStyle(metadata?.locationText == nil ? .secondary : .primary)
                .lineLimit(1)

            Divider()
                .frame(height: 14)

            Label(originText, systemImage: originIconName)
                .font(.callout)
                .foregroundStyle(metadata == nil ? .secondary : .primary)
                .lineLimit(1)

            Spacer()

            if let resolution = metadata?.resolutionLabel {
                Text(resolution)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Text(item.isVideo ? "Video" : (item.isLivePhoto ? "Live Photo" : "Photo"))
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(.quaternary.opacity(0.6), in: Capsule())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
        .overlay(alignment: .top) {
            Divider()
        }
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
