import Foundation
import Photos

/// Domain representation of a PhotoKit asset surfaced in RollTidy.
struct PhotoAssetItem: Identifiable, Hashable, Codable, Sendable {
    enum MediaType: String, Codable, Sendable {
        case photo
        case video
    }

    let id: String
    let creationDate: Date?
    let mediaType: MediaType
    let isLivePhoto: Bool
    let duration: TimeInterval

    var localIdentifier: String { id }
    var isVideo: Bool { mediaType == .video }

    var formattedDuration: String? {
        guard isVideo else { return nil }
        return Self.formatDuration(duration)
    }

    init(
        id: String,
        creationDate: Date?,
        mediaType: MediaType,
        isLivePhoto: Bool = false,
        duration: TimeInterval = 0
    ) {
        self.id = id
        self.creationDate = creationDate
        self.mediaType = mediaType
        self.isLivePhoto = isLivePhoto
        self.duration = duration
    }

    init(asset: PHAsset) {
        self.id = asset.localIdentifier
        self.creationDate = asset.creationDate
        self.mediaType = asset.mediaType == .video ? .video : .photo
        self.isLivePhoto = asset.mediaSubtypes.contains(.photoLive)
        self.duration = asset.duration
    }

    static func formatDuration(_ seconds: TimeInterval) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        }
        return String(format: "%d:%02d", minutes, secs)
    }
}
