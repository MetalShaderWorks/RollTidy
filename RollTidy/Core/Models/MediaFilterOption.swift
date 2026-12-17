import Foundation

/// Media type filter options for the workspace toolbar dropdown.
enum MediaFilterOption: String, CaseIterable, Identifiable, Sendable {
    case all = "All Unorganized"
    case photos = "Photos Only"
    case videos = "Videos Only"
    case livePhotos = "Live Photos"

    var id: String { rawValue }

    var emptyStateTitle: String {
        switch self {
        case .all:
            return "All Caught Up"
        case .photos:
            return "No Photos"
        case .videos:
            return "No Videos"
        case .livePhotos:
            return "No Live Photos"
        }
    }

    func matches(_ item: PhotoAssetItem) -> Bool {
        switch self {
        case .all:
            return true
        case .photos:
            return item.mediaType == .photo
        case .videos:
            return item.mediaType == .video
        case .livePhotos:
            return item.isLivePhoto
        }
    }

    static func filter(_ items: [PhotoAssetItem], by option: MediaFilterOption) -> [PhotoAssetItem] {
        guard option != .all else { return items }
        return items.filter { option.matches($0) }
    }
}
