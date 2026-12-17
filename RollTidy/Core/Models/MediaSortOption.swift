import Foundation

/// A date-bucketed group of media items for the Grouped by Date view mode.
struct MediaDateSection: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let items: [PhotoAssetItem]
}

/// Sort options for the toolbar sort dropdown (`Date Taken`, etc.).
enum MediaSortOption: String, CaseIterable, Identifiable, Sendable {
    case dateTaken = "Date Taken"
    case oldestFirst = "Oldest First"
    case mediaType = "Media Type"
    case duration = "Duration"

    var id: String { rawValue }

    static func sort(_ items: [PhotoAssetItem], by option: MediaSortOption) -> [PhotoAssetItem] {
        switch option {
        case .dateTaken:
            return items.sorted { ($0.creationDate ?? .distantPast) > ($1.creationDate ?? .distantPast) }
        case .oldestFirst:
            return items.sorted { ($0.creationDate ?? .distantFuture) < ($1.creationDate ?? .distantFuture) }
        case .mediaType:
            return items.sorted { lhs, rhs in
                if lhs.mediaType != rhs.mediaType {
                    return lhs.mediaType == .photo
                }
                if lhs.isLivePhoto != rhs.isLivePhoto {
                    return !lhs.isLivePhoto
                }
                return (lhs.creationDate ?? .distantPast) > (rhs.creationDate ?? .distantPast)
            }
        case .duration:
            return items.sorted { lhs, rhs in
                if lhs.duration != rhs.duration {
                    return lhs.duration > rhs.duration
                }
                return (lhs.creationDate ?? .distantPast) > (rhs.creationDate ?? .distantPast)
            }
        }
    }

    static func groupByDate(_ items: [PhotoAssetItem]) -> [MediaDateSection] {
        let calendar = Calendar.current
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale.current
        dayFormatter.dateStyle = .long
        dayFormatter.timeStyle = .none

        var orderedKeys: [String] = []
        var grouped: [String: (title: String, items: [PhotoAssetItem])] = [:]

        for item in items {
            let key: String
            let title: String
            if let date = item.creationDate {
                let startOfDay = calendar.startOfDay(for: date)
                key = String(Int(startOfDay.timeIntervalSince1970))
                title = dayFormatter.string(from: startOfDay)
            } else {
                key = "unknown"
                title = "Unknown Date"
            }

            if grouped[key] == nil {
                orderedKeys.append(key)
                grouped[key] = (title: title, items: [])
            }
            grouped[key]?.items.append(item)
        }

        return orderedKeys.compactMap { key in
            guard let entry = grouped[key] else { return nil }
            return MediaDateSection(id: key, title: entry.title, items: entry.items)
        }
    }
}
