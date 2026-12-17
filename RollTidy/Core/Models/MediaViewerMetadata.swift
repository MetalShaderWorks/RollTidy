import Foundation

/// Metadata displayed in the `MediaViewerWindow` info bar.
struct MediaViewerMetadata: Equatable, Sendable {
    let creationDate: Date?
    let locationText: String?
    let originText: String
    let pixelWidth: Int
    let pixelHeight: Int

    var resolutionLabel: String? {
        guard pixelWidth > 0, pixelHeight > 0 else { return nil }
        return "\(pixelWidth) × \(pixelHeight)"
    }

    static func formatOrigin(make: String?, model: String?) -> String {
        let trimmedMake = make?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedModel = model?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if !trimmedModel.isEmpty {
            if trimmedMake.caseInsensitiveCompare("Apple") == .orderedSame
                || trimmedModel.localizedCaseInsensitiveContains("iPhone")
                || trimmedModel.localizedCaseInsensitiveContains("iPad")
            {
                return "Origin: \(trimmedModel)"
            }
            if !trimmedMake.isEmpty && !trimmedModel.localizedCaseInsensitiveContains(trimmedMake) {
                return "Origin: \(trimmedMake) \(trimmedModel)"
            }
            return "Origin: \(trimmedModel)"
        }

        if !trimmedMake.isEmpty {
            return "Origin: \(trimmedMake)"
        }

        return "Origin: Internet"
    }

    static func formatLocationComponents(
        name: String?,
        locality: String?,
        administrativeArea: String?,
        country: String?
    ) -> String? {
        let parts = [locality, administrativeArea, country]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        if !parts.isEmpty {
            return Array(NSOrderedSet(array: parts))
                .compactMap { $0 as? String }
                .joined(separator: ", ")
        }

        let trimmedName = name?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmedName?.isEmpty == false) ? trimmedName : nil
    }
}
