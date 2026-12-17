import AppKit
import SwiftUI

struct MediaThumbnailCard: View {
    let item: MockWorkspaceData.MediaItem
    let onTap: () -> Void

    var body: some View {
        ThumbnailCardContainer(
            isSelected: item.isSelected,
            isVideo: item.isVideo,
            isLivePhoto: item.isLivePhoto,
            durationLabel: item.durationLabel ?? "0:15",
            accessibilityLabel: item.title,
            onTap: onTap
        ) {
            ZStack {
                LinearGradient(
                    colors: item.palette,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: item.sfSymbol)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(.white.opacity(0.28))
            }
        }
    }
}

struct LiveMediaThumbnailCard: View {
    let item: PhotoAssetItem
    let isSelected: Bool
    var isFlagged: Bool = false
    let thumbnailLoader: (String, CGSize) async -> NSImage?
    let onTap: () -> Void
    var onToggleSelection: (() -> Void)? = nil

    @State private var thumbnail: NSImage?

    private static let targetThumbnailSize = CGSize(width: 320, height: 320)

    var body: some View {
        ThumbnailCardContainer(
            isSelected: isSelected,
            isFlagged: isFlagged,
            isVideo: item.isVideo,
            isLivePhoto: item.isLivePhoto,
            durationLabel: item.formattedDuration,
            accessibilityLabel: item.isVideo ? "Video" : "Photo",
            onTap: onTap,
            onToggleSelection: onToggleSelection
        ) {
            Color.secondary.opacity(0.12)
                .overlay {
                    if let thumbnail {
                        Image(nsImage: thumbnail)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: item.isVideo ? "video" : "photo")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .clipped()
        }
        .task(id: item.id) {
            thumbnail = nil
            let loaded = await thumbnailLoader(item.localIdentifier, Self.targetThumbnailSize)
            if !Task.isCancelled {
                thumbnail = loaded
            }
        }
    }
}

private struct ThumbnailCardContainer<Content: View>: View {
    let isSelected: Bool
    var isFlagged: Bool = false
    let isVideo: Bool
    let isLivePhoto: Bool
    let durationLabel: String?
    let accessibilityLabel: String
    let onTap: () -> Void
    var onToggleSelection: (() -> Void)? = nil
    @ViewBuilder let content: () -> Content

    @State private var isHovering = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: handleCardTap) {
                ZStack {
                    content()

                    VStack {
                        HStack {
                            if isSelected && onToggleSelection == nil {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(.white, Color.accentColor)
                                    .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                            }
                            Spacer()
                            if isFlagged {
                                Image(systemName: "flag.fill")
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(.white)
                                    .padding(5)
                                    .background(Color.orange, in: Circle())
                                    .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                            }
                        }

                        Spacer()

                        HStack {
                            if isVideo {
                                HStack(spacing: 4) {
                                    Image(systemName: "video.fill")
                                        .font(.caption2)
                                    Text(durationLabel ?? "0:00")
                                        .font(.caption2.weight(.semibold).monospacedDigit())
                                }
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(.black.opacity(0.55), in: Capsule())
                            } else if isLivePhoto {
                                Image(systemName: "livephoto")
                                    .font(.caption2.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .padding(5)
                                    .background(.black.opacity(0.45), in: Circle())
                            }
                            Spacer()
                        }
                    }
                    .padding(7)
                }
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 2.5)
                )
                .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(accessibilityLabel)

            if let onToggleSelection, isSelected || isHovering {
                Button(action: onToggleSelection) {
                    Group {
                        if isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.white, Color.accentColor)
                                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                        } else {
                            Circle()
                                .fill(.black.opacity(0.25))
                                .overlay(
                                    Circle()
                                        .strokeBorder(.white.opacity(0.85), lineWidth: 1.5)
                                )
                                .frame(width: 18, height: 18)
                                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                        }
                    }
                    .frame(width: 24, height: 24)
                    .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .padding(4)
                .accessibilityLabel(isSelected ? "Deselect \(accessibilityLabel)" : "Select \(accessibilityLabel)")
            }
        }
        .onHover { hovering in
            isHovering = hovering
        }
    }

    private func handleCardTap() {
        if let onToggleSelection, NSEvent.modifierFlags.contains(.command) {
            onToggleSelection()
        } else {
            onTap()
        }
    }
}
