import AppKit
import Foundation
import Observation
import Photos

/// Caches and asynchronously loads PhotoKit thumbnails keyed by `localIdentifier`.
@Observable
@MainActor
final class ThumbnailCache: ThumbnailProviding {
    private let imageManager = PHCachingImageManager()
    private let cache = NSCache<NSString, NSImage>()

    init(countLimit: Int = 500) {
        cache.countLimit = countLimit
    }

    func thumbnail(for localIdentifier: String, targetSize: CGSize) async -> NSImage? {
        let cacheKey = localIdentifier as NSString
        if let cached = cache.object(forKey: cacheKey) {
            return cached
        }

        guard !Task.isCancelled else { return nil }

        let fetchResult = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil)
        guard let asset = fetchResult.firstObject else {
            return nil
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true
        options.resizeMode = .fast
        options.isSynchronous = false

        let resolvedSize = CGSize(
            width: max(targetSize.width, 1),
            height: max(targetSize.height, 1)
        )

        let image: NSImage? = await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            imageManager.requestImage(
                for: asset,
                targetSize: resolvedSize,
                contentMode: .aspectFill,
                options: options
            ) { result, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume(returning: result)
            }
        }

        if let image {
            cache.setObject(image, forKey: cacheKey)
        }

        return image
    }
}
