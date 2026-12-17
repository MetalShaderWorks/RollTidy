import Foundation

/// Persistence contract for locally flagged Review Queue asset identifiers.
protocol ReviewQueueStoring {
    func fetchFlaggedIDs() -> [String]
    func flag(_ identifiers: [String])
    func unflag(_ identifiers: [String])
    func prune(keepingValidIDs validIDs: Set<String>)
}
