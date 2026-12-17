import AppKit
import Foundation
import Photos

/// Authorization states for accessing the macOS System Photo Library.
enum PhotoAuthorizationState: Equatable, Sendable {
    case notDetermined
    case authorized
    case limited
    case denied
    case restricted

    var isAuthorized: Bool {
        self == .authorized || self == .limited
    }

    init(phStatus: PHAuthorizationStatus) {
        switch phStatus {
        case .notDetermined:
            self = .notDetermined
        case .authorized:
            self = .authorized
        case .limited:
            self = .limited
        case .denied:
            self = .denied
        case .restricted:
            self = .restricted
        @unknown default:
            self = .denied
        }
    }
}

/// Shared contract for observing System Photo Library live sync and unorganized assets.
@MainActor
protocol PhotoLibraryProviding: AnyObject {
    var authorizationState: PhotoAuthorizationState { get }
    var unorganizedItems: [PhotoAssetItem] { get }
    var unorganizedCount: Int { get }
    var dateRangeLabel: String { get }
    var isLoading: Bool { get }
    var isLiveSyncActive: Bool { get }

    func requestAuthorization() async
    func refresh() async
}

/// Shared contract for asynchronous PhotoKit thumbnail loading.
@MainActor
protocol ThumbnailProviding: AnyObject {
    func thumbnail(for localIdentifier: String, targetSize: CGSize) async -> NSImage?
}
