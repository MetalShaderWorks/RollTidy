import XCTest
@testable import RollTidy

final class MediaMetadataTests: XCTestCase {
    func testFormatLocationComponentsDeduplicatesAndJoins() {
        let formatted = MediaViewerMetadata.formatLocationComponents(
            name: "Sydney",
            locality: "Sydney",
            administrativeArea: "NSW",
            country: "Australia"
        )

        XCTAssertEqual(formatted, "Sydney, NSW, Australia")
    }

    func testFormatLocationComponentsFallsBackToNameWhenAddressFieldsEmpty() {
        let formatted = MediaViewerMetadata.formatLocationComponents(
            name: "Yosemite Valley",
            locality: nil,
            administrativeArea: " ",
            country: nil
        )

        XCTAssertEqual(formatted, "Yosemite Valley")
    }

    func testResolutionLabelReturnsNilForZeroDimensions() {
        let metadata = MediaViewerMetadata(
            creationDate: nil,
            locationText: nil,
            originText: "Origin: Internet",
            pixelWidth: 0,
            pixelHeight: 0
        )

        XCTAssertNil(metadata.resolutionLabel)
    }

    func testFormatOriginOmitsAppleMake() {
        XCTAssertEqual(
            MediaViewerMetadata.formatOrigin(make: "Apple", model: "iPhone 6"),
            "Origin: iPhone 6"
        )
        XCTAssertEqual(
            MediaViewerMetadata.formatOrigin(make: "Apple", model: "iPhone 15 Pro"),
            "Origin: iPhone 15 Pro"
        )
    }

    func testFormatOriginIncludesNonAppleMakeAndModel() {
        XCTAssertEqual(
            MediaViewerMetadata.formatOrigin(make: "Canon", model: "EOS R5"),
            "Origin: Canon EOS R5"
        )
    }

    func testFormatOriginFallsBackToInternetWhenEmpty() {
        XCTAssertEqual(
            MediaViewerMetadata.formatOrigin(make: nil, model: nil),
            "Origin: Internet"
        )
        XCTAssertEqual(
            MediaViewerMetadata.formatOrigin(make: " ", model: ""),
            "Origin: Internet"
        )
    }
}
