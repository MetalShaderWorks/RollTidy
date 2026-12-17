import XCTest
@testable import RollTidy

final class MediaFilterOptionTests: XCTestCase {
    private let standardPhoto = PhotoAssetItem(
        id: "photo-1",
        creationDate: nil,
        mediaType: .photo,
        isLivePhoto: false
    )

    private let livePhoto = PhotoAssetItem(
        id: "live-1",
        creationDate: nil,
        mediaType: .photo,
        isLivePhoto: true
    )

    private let video = PhotoAssetItem(
        id: "video-1",
        creationDate: nil,
        mediaType: .video,
        isLivePhoto: false,
        duration: 12
    )

    private var sampleItems: [PhotoAssetItem] {
        [standardPhoto, livePhoto, video]
    }

    func testAllFilterReturnsAllItems() {
        let filtered = MediaFilterOption.filter(sampleItems, by: .all)
        XCTAssertEqual(filtered.map(\.id), ["photo-1", "live-1", "video-1"])
    }

    func testPhotosFilterReturnsStandardAndLivePhotosAndExcludesVideos() {
        let filtered = MediaFilterOption.filter(sampleItems, by: .photos)
        XCTAssertEqual(filtered.map(\.id), ["photo-1", "live-1"])
        XCTAssertFalse(filtered.contains(where: { $0.mediaType == .video }))
    }

    func testVideosFilterReturnsOnlyVideos() {
        let filtered = MediaFilterOption.filter(sampleItems, by: .videos)
        XCTAssertEqual(filtered.map(\.id), ["video-1"])
    }

    func testLivePhotosFilterReturnsOnlyLivePhotos() {
        let filtered = MediaFilterOption.filter(sampleItems, by: .livePhotos)
        XCTAssertEqual(filtered.map(\.id), ["live-1"])
        XCTAssertTrue(filtered.allSatisfy(\.isLivePhoto))
    }
}
