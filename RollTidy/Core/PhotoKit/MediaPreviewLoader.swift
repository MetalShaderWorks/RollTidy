import AppKit
import AVFoundation
import CoreLocation
import Foundation
import ImageIO
import Photos

/// Loads full-resolution images and video player items from PhotoKit for media previews.
enum MediaPreviewLoader {
    /// Loads full-resolution `NSImage` for the asset with the given `localIdentifier`.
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

    /// Loads creation date, origin, resolution, and reverse-geocoded location text for `localIdentifier`.
    static func loadMetadata(for localIdentifier: String, videoAsset: AVAsset? = nil) async -> MediaViewerMetadata? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [localIdentifier], options: nil).firstObject else {
            return nil
        }

        async let locationTextTask: String? = {
            guard let location = asset.location else { return nil }
            return await reverseGeocode(location)
        }()
        async let originTextTask = loadOriginText(for: asset, videoAsset: videoAsset)

        let (locationText, originText) = await (locationTextTask, originTextTask)

        return MediaViewerMetadata(
            creationDate: asset.creationDate,
            locationText: locationText,
            originText: originText,
            pixelWidth: asset.pixelWidth,
            pixelHeight: asset.pixelHeight
        )
    }

    static func formatLocationComponents(
        name: String?,
        locality: String?,
        administrativeArea: String?,
        country: String?
    ) -> String? {
        MediaViewerMetadata.formatLocationComponents(
            name: name,
            locality: locality,
            administrativeArea: administrativeArea,
            country: country
        )
    }

    private static func loadOriginText(for asset: PHAsset, videoAsset: AVAsset?) async -> String {
        if asset.mediaType == .video {
            let resolvedAsset: AVAsset?
            if let videoAsset {
                resolvedAsset = videoAsset
            } else {
                resolvedAsset = await requestAVAsset(for: asset)
            }

            guard let avAsset = resolvedAsset else {
                return MediaViewerMetadata.formatOrigin(make: nil, model: nil)
            }

            let metadataItems = ((try? await avAsset.load(.metadata)) ?? [])
                + ((try? await avAsset.load(.commonMetadata)) ?? [])

            var make: String?
            var model: String?

            for item in metadataItems {
                if make == nil, item.identifier == .quickTimeMetadataMake || item.commonKey == .commonKeyMake {
                    make = try? await item.load(.stringValue)
                }
                if model == nil, item.identifier == .quickTimeMetadataModel || item.commonKey == .commonKeyModel {
                    model = try? await item.load(.stringValue)
                }
                if make != nil, model != nil {
                    break
                }
            }

            return MediaViewerMetadata.formatOrigin(make: make, model: model)
        } else {
            guard let data = await requestImageData(for: asset),
                  let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
            else {
                return MediaViewerMetadata.formatOrigin(make: nil, model: nil)
            }

            let make = tiff[kCGImagePropertyTIFFMake] as? String
            let model = tiff[kCGImagePropertyTIFFModel] as? String
            return MediaViewerMetadata.formatOrigin(make: make, model: model)
        }
    }

    private static func requestAVAsset(for asset: PHAsset) async -> AVAsset? {
        let options = PHVideoRequestOptions()
        options.version = .original
        options.deliveryMode = .fastFormat
        options.isNetworkAccessAllowed = true

        return await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            PHImageManager.default().requestAVAsset(forVideo: asset, options: options) { avAsset, _, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume(returning: avAsset)
            }
        }
    }

    private static func requestImageData(for asset: PHAsset) async -> Data? {
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true

        return await withCheckedContinuation { continuation in
            let lock = NSLock()
            var hasResumed = false

            PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options) { data, _, _, _ in
                lock.lock()
                defer { lock.unlock() }
                guard !hasResumed else { return }
                hasResumed = true
                continuation.resume(returning: data)
            }
        }
    }

    private static func reverseGeocode(_ location: CLLocation) async -> String {
        let geocoder = CLGeocoder()
        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(location)
            if let placemark = placemarks.first,
               let formatted = MediaViewerMetadata.formatLocationComponents(
                   name: placemark.name,
                   locality: placemark.locality,
                   administrativeArea: placemark.administrativeArea,
                   country: placemark.country
               ) {
                return formatted
            }
        } catch {
            // Fall back to coordinates if offline or geocoding is rate-limited.
        }
        return String(format: "%.4f, %.4f", location.coordinate.latitude, location.coordinate.longitude)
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
