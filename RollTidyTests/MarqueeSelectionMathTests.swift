import XCTest
@testable import RollTidy

final class MarqueeSelectionMathTests: XCTestCase {
    func testNormalizedRectMatchesAcrossAllFourDragDirections() {
        let expected = CGRect(x: 10, y: 20, width: 100, height: 60)

        let topLeftToBottomRight = MarqueeSelectionMath.normalizedRect(
            from: CGPoint(x: 10, y: 20),
            to: CGPoint(x: 110, y: 80)
        )
        let bottomRightToTopLeft = MarqueeSelectionMath.normalizedRect(
            from: CGPoint(x: 110, y: 80),
            to: CGPoint(x: 10, y: 20)
        )
        let topRightToBottomLeft = MarqueeSelectionMath.normalizedRect(
            from: CGPoint(x: 110, y: 20),
            to: CGPoint(x: 10, y: 80)
        )
        let bottomLeftToTopRight = MarqueeSelectionMath.normalizedRect(
            from: CGPoint(x: 10, y: 80),
            to: CGPoint(x: 110, y: 20)
        )

        XCTAssertEqual(topLeftToBottomRight, expected)
        XCTAssertEqual(bottomRightToTopLeft, expected)
        XCTAssertEqual(topRightToBottomLeft, expected)
        XCTAssertEqual(bottomLeftToTopRight, expected)
    }

    func testIntersectingIDsReturnsOnlyIntersectingFrames() {
        let marqueeRect = CGRect(x: 50, y: 50, width: 100, height: 100)
        let framesByID: [String: CGRect] = [
            "inside": CGRect(x: 60, y: 60, width: 30, height: 30),
            "partial": CGRect(x: 140, y: 140, width: 40, height: 40),
            "outside": CGRect(x: 200, y: 200, width: 30, height: 30),
            "adjacent": CGRect(x: 150, y: 50, width: 30, height: 30)
        ]

        let result = MarqueeSelectionMath.intersectingIDs(in: marqueeRect, framesByID: framesByID)

        XCTAssertEqual(result, ["inside", "partial"])
    }

    func testIntersectingIDsReturnsEmptySetForZeroSizeRect() {
        let framesByID: [String: CGRect] = [
            "item-1": CGRect(x: 0, y: 0, width: 100, height: 100),
            "item-2": CGRect(x: 50, y: 50, width: 50, height: 50)
        ]

        let result = MarqueeSelectionMath.intersectingIDs(
            in: CGRect(x: 50, y: 50, width: 0, height: 0),
            framesByID: framesByID
        )

        XCTAssertTrue(result.isEmpty)
    }
}
