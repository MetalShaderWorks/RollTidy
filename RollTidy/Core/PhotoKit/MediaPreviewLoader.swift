import AppKit
import AVFoundation
import Foundation
import Photos

/// Loads full-resolution images and video player items from PhotoKit for media previews.
enum MediaPreviewLoader {
    /// Loads a full-resolution `NSImage` for the asset with the given `localIdentifier`.
    static func loadFullImage(for localIdentifier: String) async -> NSImage? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil).firstObject else {
            return nil
        }

        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.isNetworkAccessAllowed = true

        return await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            PHImageManager.default().requestImage(
                for: asset,
                targetSize: PHImageManagerMaximumSize,
                contentMode: .aspectFit,
                options: options
            ) { image, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume(returning: image)
            }
        }
    }

    /// Loads a playable `AVPlayerItem` for the video asset with the given `localIdentifier`.
    static func loadPlayerItem(for localIdentifier: String) async -> AVPlayerItem? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil).firstObject else {
            return nil
        }

        if let item = await requestAVPlayerItem(for: asset, version: .current, deliveryMode: .highQualityFormat) {
            return item
        }

        // Fallback for edited, slow-mo, or iCloud videos whose `.current` composition is not directly playable.
        if let item = await requestAVPlayerItem(for: asset, version: .original, deliveryMode: .mediumQualityFormat) {
            return item
        }

        return await requestFallbackPlayerItem(for: asset)
    }

    private static func requestAVPlayerItem(
        for asset: PHAsset,
        version: PHVideoRequestOptionsVersion,
        deliveryMode: PHVideoRequestOptionsDeliveryMode
    ) async -> AVPlayerItem? {
        let options = PHVideoRequestOptions()
        options.version = version
        options.deliveryMode = deliveryMode
        options.isNetworkAccessAllowed = true

        return await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            PHImageManager.default().requestAVAsset(forVideo: asset, options: options) { avAsset, audioMix, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true

                guard let avAsset else {
                    continuation.resume(returning: nil)
                    return
                }

                let item = AVPlayerItem(asset: avAsset)
                item.audioMix = audioMix
                continuation.resume(returning: item)
            }
        }
    }

    private static func requestFallbackPlayerItem(for asset: PHAsset) async -> AVPlayerItem? {
        let options = PHVideoRequestOptions()
        options.version = .original
        options.deliveryMode = .automatic
        options.isNetworkAccessAllowed = true

        return await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            PHImageManager.default().requestPlayerItem(forVideo: asset, options: options) { playerItem, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume(returning: playerItem)
            }
        }
    }
}
