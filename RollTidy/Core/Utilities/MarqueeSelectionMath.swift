import CoreGraphics
import Foundation

/// Pure geometry helpers for rubber-band marquee selection across a media grid.
enum MarqueeSelectionMath {
    /// Returns a normalized `CGRect` with non-negative width and height for any drag direction.
    static func normalizedRect(from start: CGPoint, to end: CGPoint) -> CGRect {
        let minX = min(start.x, end.x)
        let minY = min(start.y, end.y)
        let width = abs(end.x - start.x)
        let height = abs(end.y - start.y)
        return CGRect(x: minX, y: minY, width: width, height: height)
    }

    /// Returns the set of item identifiers whose frames intersect `rect`.
    static func intersectingIDs(in rect: CGRect, framesByID: [String: CGRect]) -> Set<String> {
        guard rect.width > 0 || rect.height > 0 else { return [] }
        var result = Set<String>()
        for (id, frame) in framesByID where rect.intersects(frame) {
            result.insert(id)
        }
        return result
    }
}
