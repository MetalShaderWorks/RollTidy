import XCTest
@testable import RollTidy

final class PhotoAssetItemTests: XCTestCase {
    func testCodableRoundTripForLivePhoto() throws {
        let item = PhotoAssetItem(
            id: "live-photo-1",
            creationDate: Date(timeIntervalSince1970: 1_700_000_000),
            mediaType: .photo,
            isLivePhoto: true,
            duration: 0
        )

        let data = try JSONEncoder().encode(item)
        let decoded = try JSONDecoder().decode(PhotoAssetItem.self, from: data)

        XCTAssertEqual(decoded, item)
        XCTAssertEqual(decoded.id, "live-photo-1")
        XCTAssertEqual(decoded.mediaType, .photo)
        XCTAssertTrue(decoded.isLivePhoto)
        XCTAssertEqual(decoded.duration, 0)
    }

    func testCodableRoundTripForVideo() throws {
        let item = PhotoAssetItem(
            id: "video-1",
            creationDate: Date(timeIntervalSince1970: 1_700_000_123),
            mediaType: .video,
            isLivePhoto: false,
            duration: 42.5
        )

        let data = try JSONEncoder().encode(item)
        let decoded = try JSONDecoder().decode(PhotoAssetItem.self, from: data)

        XCTAssertEqual(decoded, item)
        XCTAssertEqual(decoded.id, "video-1")
        XCTAssertEqual(decoded.mediaType, .video)
        XCTAssertFalse(decoded.isLivePhoto)
        XCTAssertEqual(decoded.duration, 42.5)
    }

    func testHashableEqualityForLivePhotoAndVideo() {
        let date = Date(timeIntervalSince1970: 1_700_000_500)

        let livePhotoA = PhotoAssetItem(
            id: "asset-live",
            creationDate: date,
            mediaType: .photo,
            isLivePhoto: true
        )
        let livePhotoB = PhotoAssetItem(
            id: "asset-live",
            creationDate: date,
            mediaType: .photo,
            isLivePhoto: true
        )

        let videoA = PhotoAssetItem(
            id: "asset-video",
            creationDate: nil,
            mediaType: .video,
            isLivePhoto: false,
            duration: 15
        )
        let videoB = PhotoAssetItem(
            id: "asset-video",
            creationDate: nil,
            mediaType: .video,
            isLivePhoto: false,
            duration: 15
        )
        let videoDifferentDuration = PhotoAssetItem(
            id: "asset-video",
            creationDate: nil,
            mediaType: .video,
            isLivePhoto: false,
            duration: 20
        )

        XCTAssertEqual(livePhotoA, livePhotoB)
        XCTAssertEqual(livePhotoA.hashValue, livePhotoB.hashValue)

        XCTAssertEqual(videoA, videoB)
        XCTAssertEqual(videoA.hashValue, videoB.hashValue)

        XCTAssertNotEqual(livePhotoA, videoA)
        XCTAssertNotEqual(videoA, videoDifferentDuration)

        let set: Set<PhotoAssetItem> = [livePhotoA, livePhotoB, videoA, videoB]
        XCTAssertEqual(set.count, 2)
    }
}
