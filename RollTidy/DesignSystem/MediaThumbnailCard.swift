import SwiftUI

struct MediaThumbnailCard: View {
    let item: MockWorkspaceData.MediaItem
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack {
                LinearGradient(
                    colors: item.palette,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Image(systemName: item.sfSymbol)
                    .font(.system(size: 28, weight: .medium))
                    .foregroundStyle(.white.opacity(0.28))

                VStack {
                    HStack {
                        if item.isSelected {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.white, Color.accentColor)
                                .shadow(color: .black.opacity(0.25), radius: 2, y: 1)
                        }
                        Spacer()
                    }

                    Spacer()

                    HStack {
                        if item.isVideo {
                            HStack(spacing: 4) {
                                Image(systemName: "video.fill")
                                    .font(.caption2)
                                Text(item.durationLabel ?? "0:15")
                                    .font(.caption2.weight(.semibold).monospacedDigit())
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(.black.opacity(0.55), in: Capsule())
                        } else if item.isLivePhoto {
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
                    .strokeBorder(item.isSelected ? Color.accentColor : Color.clear, lineWidth: 2.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
    }
}
