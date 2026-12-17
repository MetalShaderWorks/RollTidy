import XCTest
@testable import RollTidy

final class UnorganizedAssetFetcherTests: XCTestCase {
    func testFilterUnorganizedIdentifiersExcludesAlbumAssetsAndPreservesOrder() {
        let allIDs = ["a1", "a2", "a3", "a4", "a5"]
        let albumIDs: Set<String> = ["a2", "a4"]

        let result = UnorganizedAssetFetcher.filterUnorganizedIdentifiers(
            allAssetIDs: allIDs,
            albumAssetIDs: albumIDs
        )

        XCTAssertEqual(result, ["a1", "a3", "a5"])
    }

    func testFormatDateRangeEmptyReturnsNoItems() {
        XCTAssertEqual(UnorganizedAssetFetcher.formatDateRange(dates: []), "No items")
    }

    func testFormatDurationFormatsMinutesAndHours() {
        XCTAssertEqual(PhotoAssetItem.formatDuration(14), "0:14")
        XCTAssertEqual(PhotoAssetItem.formatDuration(75), "1:15")
        XCTAssertEqual(PhotoAssetItem.formatDuration(3665), "1:01:05")
    }
}
