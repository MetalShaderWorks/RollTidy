import XCTest
@testable import RollTidy

final class MediaSearchMatcherTests: XCTestCase {
    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        let components = DateComponents(year: year, month: month, day: day, hour: 12)
        return Calendar.current.date(from: components)!
    }

    private let decemberPhoto = PhotoAssetItem(
        id: "photo-dec",
        creationDate: makeDate(year: 2025, month: 12, day: 10),
        mediaType: .photo,
        isLivePhoto: false
    )

    private let decemberLivePhoto = PhotoAssetItem(
        id: "live-dec",
        creationDate: makeDate(year: 2025, month: 12, day: 12),
        mediaType: .photo,
        isLivePhoto: true
    )

    private let decemberVideo = PhotoAssetItem(
        id: "video-dec",
        creationDate: makeDate(year: 2025, month: 12, day: 15),
        mediaType: .video,
        isLivePhoto: false,
        duration: 69
    )

    private let julyVideo = PhotoAssetItem(
        id: "video-jul",
        creationDate: makeDate(year: 2025, month: 7, day: 4),
        mediaType: .video,
        isLivePhoto: false,
        duration: 25
    )

    private var sampleItems: [PhotoAssetItem] {
        [decemberPhoto, decemberLivePhoto, decemberVideo, julyVideo]
    }

    func testEmptyAndWhitespaceQueriesReturnAllItems() {
        let emptyResult = MediaSearchMatcher.filter(sampleItems, query: "")
        let whitespaceResult = MediaSearchMatcher.filter(sampleItems, query: "   \t\n  ")

        XCTAssertEqual(emptyResult.map(\.id), sampleItems.map(\.id))
        XCTAssertEqual(whitespaceResult.map(\.id), sampleItems.map(\.id))
    }

    func testMultiTokenAndQueryMatchesOnlyVideosFromDecember() {
        let result = MediaSearchMatcher.filter(sampleItems, query: "dec video")
        XCTAssertEqual(result.map(\.id), ["video-dec"])
    }

    func testLiveQueryMatchesLivePhotosAndExcludesStandardPhotosAndVideos() {
        let result = MediaSearchMatcher.filter(sampleItems, query: "live")
        XCTAssertEqual(result.map(\.id), ["live-dec"])
    }

    func testDurationQueryMatchesVideoWithFormattedDuration() {
        let result = MediaSearchMatcher.filter(sampleItems, query: "1:09")
        XCTAssertEqual(result.map(\.id), ["video-dec"])
    }

    func testFlaggedQueryMatchesOnlyFlaggedItems() {
        let flaggedIDs: Set<String> = ["photo-dec", "video-jul"]
        let result = MediaSearchMatcher.filter(sampleItems, query: "flagged") { flaggedIDs.contains($0) }

        XCTAssertEqual(result.map(\.id), ["photo-dec", "video-jul"])
    }
}
