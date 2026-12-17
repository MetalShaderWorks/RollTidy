import Foundation
import Photos

/// PhotoKit helpers for reading Apple Photos albums and organizing assets into them.
enum AlbumManager {
    static func fetchAlbums() -> [PhotoAlbumItem] {
        let nonHiddenOptions = PHFetchOptions()
        nonHiddenOptions.includeHiddenAssets = false

        var collected: [PhotoAlbumItem] = []

        let favoritesResult = PHAssetCollection.fetchAssetCollections(
            with: .smartAlbum,
            subtype: .smartAlbumFavorites,
            options: nil
        )
        favoritesResult.enumerateObjects { collection, _, _ in
            // On macOS, estimatedAssetCount can be NSNotFound for smart albums.
            let count = PHAsset.fetchAssets(in: collection, options: nonHiddenOptions).count
            collected.append(
                PhotoAlbumItem(
                    id: collection.localIdentifier,
                    title: collection.localizedTitle ?? "Favorites",
                    assetCount: count,
                    isFavorites: true
                )
            )
        }

        let userAlbumsResult = PHAssetCollection.fetchAssetCollections(
            with: .album,
            subtype: .albumRegular,
            options: nil
        )
        userAlbumsResult.enumerateObjects { collection, _, _ in
            let count = PHAsset.fetchAssets(in: collection, options: nonHiddenOptions).count
            collected.append(
                PhotoAlbumItem(
                    id: collection.localIdentifier,
                    title: collection.localizedTitle ?? "Untitled Album",
                    assetCount: count,
                    isFavorites: false
                )
            )
        }

        return PhotoAlbumItem.sortAlbums(collected)
    }

    static func fetchAssets(inAlbum localIdentifier: String) -> [PhotoAssetItem] {
        guard let collection = PHAssetCollection.fetchAssetCollections(
            withLocalIdentifiers: [localIdentifier],
            options: nil
        ).firstObject else {
            return []
        }

        let options = PHFetchOptions()
        options.includeHiddenAssets = false
        options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]

        let assets = PHAsset.fetchAssets(in: collection, options: options)
        var items: [PhotoAssetItem] = []
        items.reserveCapacity(assets.count)
        assets.enumerateObjects { asset, _, _ in
            items.append(PhotoAssetItem(asset: asset))
        }
        return items
    }

    static func createAlbum(title: String, initialAssetIDs: [String] = []) async throws -> String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            throw NSError(
                domain: "RollTidy.AlbumManager",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Album name cannot be empty."]
            )
        }

        nonisolated(unsafe) var createdIdentifier = ""
        try await PHPhotoLibrary.shared().performChanges {
            let request = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: trimmed)
            createdIdentifier = request.placeholderForCreatedAssetCollection.localIdentifier

            if !initialAssetIDs.isEmpty {
                let assets = PHAsset.fetchAssets(withLocalIdentifiers: initialAssetIDs, options: nil)
                if assets.count > 0 {
                    request.addAssets(assets)
                }
            }
        }

        return createdIdentifier
    }

    static func addAssets(_ assetIDs: [String], toAlbum albumID: String) async throws {
        guard !assetIDs.isEmpty else { return }

        guard let collection = PHAssetCollection.fetchAssetCollections(
            withLocalIdentifiers: [albumID],
            options: nil
        ).firstObject else {
            return
        }

        let assets = PHAsset.fetchAssets(withLocalIdentifiers: assetIDs, options: nil)
        guard assets.count > 0 else { return }

        try await PHPhotoLibrary.shared().performChanges {
            PHAssetCollectionChangeRequest(for: collection)?.addAssets(assets)
        }
    }
}
