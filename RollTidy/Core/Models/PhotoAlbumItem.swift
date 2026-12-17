import Foundation

/// Domain representation of an Apple Photos album surfaced in the sidebar and inspector.
struct PhotoAlbumItem: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let assetCount: Int
    let isFavorites: Bool

    var systemImage: String {
        isFavorites ? "star.fill" : "photo.on.rectangle"
    }

    static func sortAlbums(_ albums: [PhotoAlbumItem]) -> [PhotoAlbumItem] {
        albums.sorted { lhs, rhs in
            if lhs.isFavorites != rhs.isFavorites {
                return lhs.isFavorites
            }
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}

/// Active navigation destination in the left sidebar.
enum SidebarDestination: Hashable, Sendable {
    case inbox(TriageInboxSection)
    case album(String)
}
