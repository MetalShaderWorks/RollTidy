import Foundation
import Photos

/// Fetches and formats unorganized PhotoKit assets that do not belong to any user-created album.
struct UnorganizedAssetFetcher {
    /// Filters `allAssetIDs` down to identifiers not present in `albumAssetIDs`, preserving order.
    static func filterUnorganizedIdentifiers(
        allAssetIDs: [String],
        albumAssetIDs: Set<String>
    ) -> [String] {
        allAssetIDs.filter { !albumAssetIDs.contains($0) }
    }

    /// Formats a collection of asset creation dates into a compact display range.
    static func formatDateRange(dates: [Date]) -> String {
        guard let minDate = dates.min(), let maxDate = dates.max() else {
            return "No items"
        }

        let calendar = Calendar.current
        let fullFormatter = DateFormatter()
        fullFormatter.locale = Locale.current
        fullFormatter.dateFormat = "MMM d, yyyy"

        if calendar.isDate(minDate, inSameDayAs: maxDate) {
            return fullFormatter.string(from: minDate)
        }

        let minYear = calendar.component(.year, from: minDate)
        let maxYear = calendar.component(.year, from: maxDate)

        if minYear == maxYear {
            let shortFormatter = DateFormatter()
            shortFormatter.locale = Locale.current
            shortFormatter.dateFormat = "MMM d"
            return "\(shortFormatter.string(from: minDate)) – \(fullFormatter.string(from: maxDate))"
        }

        return "\(fullFormatter.string(from: minDate)) – \(fullFormatter.string(from: maxDate))"
    }

    /// Fetches all non-hidden assets not belonging to any user-created album, sorted newest first.
    static func fetchUnorganizedAssets() -> [PhotoAssetItem] {
        var albumAssetIDs = Set<String>()
        let albums = PHAssetCollection.fetchAssetCollections(
            with: .album,
            subtype: .albumRegular,
            options: nil
        )
        albums.enumerateObjects { collection, _, _ in
            let assetsInAlbum = PHAsset.fetchAssets(in: collection, options: nil)
            assetsInAlbum.enumerateObjects { asset, _, _ in
                albumAssetIDs.insert(asset.localIdentifier)
            }
        }

        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        fetchOptions.includeHiddenAssets = false

        let allAssets = PHAsset.fetchAssets(with: fetchOptions)
        var unorganizedItems: [PhotoAssetItem] = []
        unorganizedItems.reserveCapacity(allAssets.count)

        allAssets.enumerateObjects { asset, _, _ in
            if !albumAssetIDs.contains(asset.localIdentifier) {
                unorganizedItems.append(PhotoAssetItem(asset: asset))
            }
        }

        return unorganizedItems
    }
}
