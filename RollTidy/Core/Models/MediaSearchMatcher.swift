import Foundation

/// Fast, in-memory MVP 1.0 search matcher over `PhotoAssetItem` metadata.
enum MediaSearchMatcher {
    private static let searchDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "d MMM MMMM yyyy"
        return formatter
    }()

    static func filter(
        _ items: [PhotoAssetItem],
        query: String,
        isFlagged: (String) -> Bool = { _ in false }
    ) -> [PhotoAssetItem] {
        let tokens = query
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)

        guard !tokens.isEmpty else { return items }

        return items.filter { item in
            let haystack = searchableText(for: item, isFlagged: isFlagged(item.id))
            return tokens.allSatisfy { haystack.contains($0) }
        }
    }

    static func searchableText(for item: PhotoAssetItem, isFlagged: Bool) -> String {
        var parts: [String] = []

        if item.isVideo {
            parts.append("video")
            if let duration = item.formattedDuration {
                parts.append(duration)
            }
        } else {
            parts.append("photo")
            if item.isLivePhoto {
                parts.append("live live photo")
            }
        }

        if let creationDate = item.creationDate {
            parts.append(searchDateFormatter.string(from: creationDate))
        }

        if isFlagged {
            parts.append("flagged")
        }

        return parts.joined(separator: " ").lowercased()
    }
}
