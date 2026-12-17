import Foundation
import Observation
import Photos

/// Live-syncing PhotoKit service that tracks authorization and unorganized library assets.
@Observable
@MainActor
final class PhotoLibraryService: NSObject, PhotoLibraryProviding, PHPhotoLibraryChangeObserver {
    private(set) var authorizationState: PhotoAuthorizationState
    private(set) var unorganizedItems: [PhotoAssetItem] = []
    private(set) var flaggedIdentifiers: Set<String> = []
    private(set) var reviewQueueItems: [PhotoAssetItem] = []
    private(set) var dateRangeLabel: String = ""
    private(set) var albums: [PhotoAlbumItem] = []
    private(set) var activeAlbumID: String?
    private(set) var selectedAlbumItems: [PhotoAssetItem] = []
    private(set) var isLoading: Bool = false

    var unorganizedCount: Int { unorganizedItems.count }
    var reviewQueueCount: Int { reviewQueueItems.count }
    var isLiveSyncActive: Bool { authorizationState.isAuthorized }

    private let reviewQueueStore: (any ReviewQueueStoring)?
    private var isObserverRegistered = false

    init(reviewQueueStore: (any ReviewQueueStoring)? = nil) {
        self.reviewQueueStore = reviewQueueStore
        self.authorizationState = PhotoAuthorizationState(
            phStatus: PHPhotoLibrary.authorizationStatus(for: .readWrite)
        )
        super.init()

        if authorizationState.isAuthorized {
            registerObserverIfNeeded()
            Task {
                await refresh()
            }
        }
    }

    deinit {
        PHPhotoLibrary.shared().unregisterChangeObserver(self)
    }

    func requestAuthorization() async {
        let status = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
        authorizationState = PhotoAuthorizationState(phStatus: status)

        if authorizationState.isAuthorized {
            registerObserverIfNeeded()
            await refresh()
        } else {
            unorganizedItems = []
            flaggedIdentifiers = []
            reviewQueueItems = []
            dateRangeLabel = ""
            albums = []
            activeAlbumID = nil
            selectedAlbumItems = []
        }
    }

    func refresh() async {
        guard authorizationState.isAuthorized else { return }

        isLoading = true
        defer { isLoading = false }

        let flaggedIDs = reviewQueueStore?.fetchFlaggedIDs() ?? []
        let currentAlbumID = activeAlbumID

        let (items, flaggedAssetsByID, fetchedAlbums, albumItems) = await Task.detached(priority: .userInitiated) {
            let unorganized = UnorganizedAssetFetcher.fetchUnorganizedAssets()
            let flaggedByID = Self.fetchAssetsByID(for: flaggedIDs)
            let albums = AlbumManager.fetchAlbums()
            let selectedItems = currentAlbumID.map { AlbumManager.fetchAssets(inAlbum: $0) } ?? []
            return (unorganized, flaggedByID, albums, selectedItems)
        }.value

        unorganizedItems = items
        albums = fetchedAlbums
        selectedAlbumItems = albumItems
        dateRangeLabel = UnorganizedAssetFetcher.formatDateRange(
            dates: items.compactMap(\.creationDate)
        )
        applyReviewQueue(flaggedIDs: flaggedIDs, assetsByID: flaggedAssetsByID, pruneMissing: true)
    }

    func isFlagged(_ id: String) -> Bool {
        flaggedIdentifiers.contains(id)
    }

    func flagForReview(_ identifiers: [String]) {
        guard !identifiers.isEmpty else { return }
        reviewQueueStore?.flag(identifiers)
        reloadReviewQueue()
    }

    func removeFromReview(_ identifiers: [String]) {
        guard !identifiers.isEmpty else { return }
        reviewQueueStore?.unflag(identifiers)
        reloadReviewQueue()
    }

    func trashAssets(_ identifiers: [String]) async throws {
        guard !identifiers.isEmpty else { return }

        let assets = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: nil)
        if assets.count > 0 {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.deleteAssets(assets)
            }
        }

        reviewQueueStore?.unflag(identifiers)
        await refresh()
    }

    func loadAlbumAssets(for albumID: String) async {
        activeAlbumID = albumID
        guard authorizationState.isAuthorized else {
            selectedAlbumItems = []
            return
        }

        let items = await Task.detached(priority: .userInitiated) {
            AlbumManager.fetchAssets(inAlbum: albumID)
        }.value

        selectedAlbumItems = items
    }

    func createAlbum(title: String, addingAssetIDs assetIDs: [String] = []) async throws -> String {
        let albumID = try await AlbumManager.createAlbum(title: title, initialAssetIDs: assetIDs)
        await refresh()
        return albumID
    }

    func addAssets(_ assetIDs: [String], toAlbum albumID: String) async throws {
        try await AlbumManager.addAssets(assetIDs, toAlbum: albumID)
        await refresh()
    }

    nonisolated func photoLibraryDidChange(_ changeInstance: PHChange) {
        Task { @MainActor [weak self] in
            await self?.refresh()
        }
    }

    private func reloadReviewQueue() {
        guard let reviewQueueStore else {
            flaggedIdentifiers = []
            reviewQueueItems = []
            return
        }

        let flaggedIDs = reviewQueueStore.fetchFlaggedIDs()
        guard !flaggedIDs.isEmpty, authorizationState.isAuthorized else {
            flaggedIdentifiers = Set(flaggedIDs)
            reviewQueueItems = []
            return
        }

        let assetsByID = Self.fetchAssetsByID(for: flaggedIDs)
        applyReviewQueue(flaggedIDs: flaggedIDs, assetsByID: assetsByID, pruneMissing: false)
    }

    private func applyReviewQueue(
        flaggedIDs: [String],
        assetsByID: [String: PhotoAssetItem],
        pruneMissing: Bool
    ) {
        guard let reviewQueueStore else {
            flaggedIdentifiers = []
            reviewQueueItems = []
            return
        }

        let validIDs = Set(assetsByID.keys)
        if pruneMissing, !flaggedIDs.isEmpty {
            reviewQueueStore.prune(keepingValidIDs: validIDs)
        }

        let currentIDs = pruneMissing ? flaggedIDs.filter { validIDs.contains($0) } : flaggedIDs
        flaggedIdentifiers = Set(currentIDs)
        reviewQueueItems = currentIDs.compactMap { assetsByID[$0] }
    }

    nonisolated private static func fetchAssetsByID(for identifiers: [String]) -> [String: PhotoAssetItem] {
        guard !identifiers.isEmpty else { return [:] }

        let options = PHFetchOptions()
        options.includeHiddenAssets = false
        let result = PHAsset.fetchAssets(withLocalIdentifiers: identifiers, options: options)

        var assetsByID: [String: PhotoAssetItem] = [:]
        assetsByID.reserveCapacity(result.count)
        result.enumerateObjects { asset, _, _ in
            assetsByID[asset.localIdentifier] = PhotoAssetItem(asset: asset)
        }
        return assetsByID
    }

    private func registerObserverIfNeeded() {
        guard !isObserverRegistered else { return }
        PHPhotoLibrary.shared().register(self)
        isObserverRegistered = true
    }
}
