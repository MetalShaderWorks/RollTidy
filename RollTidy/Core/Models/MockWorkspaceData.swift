import SwiftUI

/// Static mock data for Stage 1 Step 1 (no PhotoKit or mutable business logic).
enum MockWorkspaceData {
    struct SidebarItem: Identifiable, Hashable {
        let id: String
        let title: String
        let systemImage: String
        let count: Int?
        let isSelected: Bool

        init(id: String, title: String, systemImage: String, count: Int? = nil, isSelected: Bool = false) {
            self.id = id
            self.title = title
            self.systemImage = systemImage
            self.count = count
            self.isSelected = isSelected
        }
    }

    struct MediaItem: Identifiable, Hashable {
        let id: Int
        let title: String
        let isSelected: Bool
        let isVideo: Bool
        let isLivePhoto: Bool
        let durationLabel: String?
        let palette: [Color]
        let sfSymbol: String
    }

    static let triageInboxItems: [SidebarItem] = [
        SidebarItem(id: "unorganized", title: "Unorganized", systemImage: "tray.full.fill", count: 3412, isSelected: true),
        SidebarItem(id: "review", title: "Review Queue", systemImage: "eye", count: 428),
        SidebarItem(id: "duplicates", title: "Duplicates & Similar", systemImage: "square.on.square", count: 184),
        SidebarItem(id: "screenshots", title: "Screenshots & Clutter", systemImage: "camera.viewfinder", count: 892),
        SidebarItem(id: "videos", title: "Unsorted Videos", systemImage: "video", count: 215)
    ]

    static let smartSuggestionItems: [SidebarItem] = [
        SidebarItem(id: "events", title: "Auto-Group by Event", systemImage: "calendar.badge.clock"),
        SidebarItem(id: "untagged", title: "Untagged & Missing Dates", systemImage: "tag"),
        SidebarItem(id: "bursts", title: "Burst Clean-up", systemImage: "square.stack.3d.down.right"),
        SidebarItem(id: "lowquality", title: "Low Quality / Blurred", systemImage: "sparkles.rectangle.stack")
    ]

    static let applePhotosAlbums: [SidebarItem] = [
        SidebarItem(id: "favorites", title: "Favorites", systemImage: "star.fill", count: 412),
        SidebarItem(id: "travel", title: "Travel & Trips", systemImage: "airplane"),
        SidebarItem(id: "family", title: "Family & Friends", systemImage: "person.2"),
        SidebarItem(id: "nature", title: "Nature & Outdoors", systemImage: "leaf")
    ]

    static let destinationAlbums: [String] = [
        "Yosemite 2026",
        "Family",
        "Travel & Trips"
    ]

    static let quickTags: [String] = [
        "Travel",
        "Nature",
        "Family"
    ]

    static let filterOptions: [String] = [
        "All Unorganized",
        "Photos Only",
        "Videos Only",
        "Live Photos"
    ]

    static let sortOptions: [String] = [
        "Date Taken",
        "File Size",
        "Media Type"
    ]

    static let eventGroupTitle = "October 14, 2026 — Yosemite Trip (14 selected)"
    static let suggestedEventAlbumName = "Yosemite Trip Oct 2026"
    static let selectionSummary = "Selected: 14 Items (12 Photos, 2 Videos)"
    static let selectionFooter = "14 items • 54.2 MB •\nLocation: Yosemite National Park •\nDirectly modifies Apple Photos"
    static let statusBarLeft = "Connected directly to Apple Photos Library • All changes sync in-place"
    static let statusBarRight = "Selected: 14 items • 54.2 MB"

    static let mediaItems: [MediaItem] = [
        MediaItem(id: 1, title: "Valley River", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.25, green: 0.50, blue: 0.72), Color(red: 0.19, green: 0.36, blue: 0.24)], sfSymbol: "mountain.2.fill"),
        MediaItem(id: 2, title: "Half Dome Mist", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.34, green: 0.56, blue: 0.75), Color(red: 0.24, green: 0.42, blue: 0.28)], sfSymbol: "sun.max.fill"),
        MediaItem(id: 3, title: "Trail Overlook", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.28, green: 0.52, blue: 0.68), Color(red: 0.30, green: 0.40, blue: 0.32)], sfSymbol: "figure.hiking"),
        MediaItem(id: 4, title: "Glacier Point Duo", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.22, green: 0.54, blue: 0.84), Color(red: 0.42, green: 0.44, blue: 0.46)], sfSymbol: "person.2.fill"),
        MediaItem(id: 5, title: "Meadow Walk", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.31, green: 0.58, blue: 0.78), Color(red: 0.22, green: 0.44, blue: 0.25)], sfSymbol: "tree.fill"),
        MediaItem(id: 6, title: "Summit Portrait", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.26, green: 0.48, blue: 0.76), Color(red: 0.35, green: 0.38, blue: 0.29)], sfSymbol: "camera.fill"),

        MediaItem(id: 7, title: "Mirror Lake", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.30, green: 0.55, blue: 0.77), Color(red: 0.20, green: 0.35, blue: 0.28)], sfSymbol: "water.waves"),
        MediaItem(id: 8, title: "Trail Selfie", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.38, green: 0.58, blue: 0.74), Color(red: 0.48, green: 0.36, blue: 0.26)], sfSymbol: "person.crop.circle.fill"),
        MediaItem(id: 9, title: "Ridge Backpack", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.24, green: 0.52, blue: 0.78), Color(red: 0.29, green: 0.44, blue: 0.30)], sfSymbol: "backpack.fill"),
        MediaItem(id: 10, title: "Granite Ledge", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.27, green: 0.50, blue: 0.73), Color(red: 0.39, green: 0.41, blue: 0.38)], sfSymbol: "mountain.2.fill"),
        MediaItem(id: 11, title: "Cabin Dinner", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.56, green: 0.34, blue: 0.18), Color(red: 0.28, green: 0.16, blue: 0.10)], sfSymbol: "fork.knife"),
        MediaItem(id: 12, title: "Merced Rapids", isSelected: false, isVideo: false, isLivePhoto: true, durationLabel: nil, palette: [Color(red: 0.21, green: 0.45, blue: 0.56), Color(red: 0.15, green: 0.29, blue: 0.22)], sfSymbol: "drop.fill"),

        MediaItem(id: 13, title: "Canyon Reflection", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.29, green: 0.56, blue: 0.79), Color(red: 0.21, green: 0.39, blue: 0.27)], sfSymbol: "sparkles"),
        MediaItem(id: 14, title: "Golden Hour Selfie", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.44, green: 0.56, blue: 0.68), Color(red: 0.52, green: 0.39, blue: 0.28)], sfSymbol: "person.2.fill"),
        MediaItem(id: 15, title: "Campfire Clip", isSelected: false, isVideo: true, isLivePhoto: false, durationLabel: "0:24", palette: [Color(red: 0.49, green: 0.36, blue: 0.25), Color(red: 0.22, green: 0.31, blue: 0.21)], sfSymbol: "video.fill"),
        MediaItem(id: 16, title: "Valley Stream", isSelected: true, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.27, green: 0.54, blue: 0.78), Color(red: 0.22, green: 0.38, blue: 0.26)], sfSymbol: "leaf.fill"),
        MediaItem(id: 17, title: "Pine Trail Video", isSelected: false, isVideo: true, isLivePhoto: false, durationLabel: "0:14", palette: [Color(red: 0.25, green: 0.47, blue: 0.64), Color(red: 0.18, green: 0.32, blue: 0.22)], sfSymbol: "video.fill"),
        MediaItem(id: 18, title: "Sunset Switchback", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.47, green: 0.52, blue: 0.62), Color(red: 0.36, green: 0.33, blue: 0.24)], sfSymbol: "figure.walk"),

        MediaItem(id: 19, title: "River Pan", isSelected: false, isVideo: true, isLivePhoto: false, durationLabel: "0:45", palette: [Color(red: 0.24, green: 0.49, blue: 0.67), Color(red: 0.17, green: 0.33, blue: 0.23)], sfSymbol: "video.fill"),
        MediaItem(id: 20, title: "El Capitan View", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.32, green: 0.54, blue: 0.72), Color(red: 0.26, green: 0.41, blue: 0.28)], sfSymbol: "mountain.2.fill"),
        MediaItem(id: 21, title: "Group Overlook", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.36, green: 0.56, blue: 0.73), Color(red: 0.33, green: 0.39, blue: 0.30)], sfSymbol: "person.3.fill"),
        MediaItem(id: 22, title: "Sentinel Dome", isSelected: false, isVideo: false, isLivePhoto: true, durationLabel: nil, palette: [Color(red: 0.26, green: 0.51, blue: 0.76), Color(red: 0.28, green: 0.36, blue: 0.29)], sfSymbol: "sun.haze.fill"),
        MediaItem(id: 23, title: "Meadow Hike", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.31, green: 0.54, blue: 0.71), Color(red: 0.35, green: 0.42, blue: 0.27)], sfSymbol: "figure.hiking"),
        MediaItem(id: 24, title: "Dusk Trail", isSelected: false, isVideo: false, isLivePhoto: false, durationLabel: nil, palette: [Color(red: 0.28, green: 0.46, blue: 0.63), Color(red: 0.27, green: 0.31, blue: 0.24)], sfSymbol: "moon.stars.fill")
    ]

    static var previewSelectedItems: [MediaItem] {
        Array(mediaItems.filter(\.isSelected).prefix(8))
    }
}
