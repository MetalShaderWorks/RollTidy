import XCTest
@testable import RollTidy

final class MediaSortOptionTests: XCTestCase {
    private let calendar = Calendar.current

    private func makeDate(year: Int, month: Int, day: Int, hour: Int = 12, minute: Int = 0) -> Date {
        let components = DateComponents(
            calendar: calendar,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )
        return components.date!
    }

    func testDateTakenSortsNewestFirstAndOldestFirstSortsOldestFirst() {
        let oldest = PhotoAssetItem(
            id: "oldest",
            creationDate: makeDate(year: 2024, month: 1, day: 10),
            mediaType: .photo
        )
        let middle = PhotoAssetItem(
            id: "middle",
            creationDate: makeDate(year: 2024, month: 6, day: 15),
            mediaType: .photo
        )
        let newest = PhotoAssetItem(
            id: "newest",
            creationDate: makeDate(year: 2025, month: 3, day: 20),
            mediaType: .photo
        )
        let undated = PhotoAssetItem(
            id: "undated",
            creationDate: nil,
            mediaType: .photo
        )

        let input = [middle, undated, oldest, newest]

        let newestFirst = MediaSortOption.sort(input, by: .dateTaken)
        XCTAssertEqual(newestFirst.map(\.id), ["newest", "middle", "oldest", "undated"])

        let oldestFirst = MediaSortOption.sort(input, by: .oldestFirst)
        XCTAssertEqual(oldestFirst.map(\.id), ["oldest", "middle", "newest", "undated"])
    }

    func testMediaTypeGroupsStandardPhotosLivePhotosAndVideosDeterministically() {
        let olderStandardPhoto = PhotoAssetItem(
            id: "photo-old",
            creationDate: makeDate(year: 2024, month: 2, day: 1),
            mediaType: .photo,
            isLivePhoto: false
        )
        let newerStandardPhoto = PhotoAssetItem(
            id: "photo-new",
            creationDate: makeDate(year: 2024, month: 5, day: 1),
            mediaType: .photo,
            isLivePhoto: false
        )
        let olderLivePhoto = PhotoAssetItem(
            id: "live-old",
            creationDate: makeDate(year: 2024, month: 3, day: 1),
            mediaType: .photo,
            isLivePhoto: true
        )
        let newerLivePhoto = PhotoAssetItem(
            id: "live-new",
            creationDate: makeDate(year: 2024, month: 7, day: 1),
            mediaType: .photo,
            isLivePhoto: true
        )
        let olderVideo = PhotoAssetItem(
            id: "video-old",
            creationDate: makeDate(year: 2024, month: 4, day: 1),
            mediaType: .video,
            duration: 10
        )
        let newerVideo = PhotoAssetItem(
            id: "video-new",
            creationDate: makeDate(year: 2024, month: 8, day: 1),
            mediaType: .video,
            duration: 5
        )

        let input = [
            olderVideo,
            olderLivePhoto,
            olderStandardPhoto,
            newerVideo,
            newerLivePhoto,
            newerStandardPhoto
        ]

        let sorted = MediaSortOption.sort(input, by: .mediaType)
        XCTAssertEqual(
            sorted.map(\.id),
            ["photo-new", "photo-old", "live-new", "live-old", "video-new", "video-old"]
        )
    }

    func testDurationSortsLongestDurationFirst() {
        let shortVideo = PhotoAssetItem(
            id: "video-short",
            creationDate: makeDate(year: 2024, month: 6, day: 1),
            mediaType: .video,
            duration: 4.5
        )
        let longVideo = PhotoAssetItem(
            id: "video-long",
            creationDate: makeDate(year: 2024, month: 1, day: 1),
            mediaType: .video,
            duration: 120.0
        )
        let mediumVideoOlder = PhotoAssetItem(
            id: "video-medium-old",
            creationDate: makeDate(year: 2024, month: 2, day: 1),
            mediaType: .video,
            duration: 30.0
        )
        let mediumVideoNewer = PhotoAssetItem(
            id: "video-medium-new",
            creationDate: makeDate(year: 2024, month: 9, day: 1),
            mediaType: .video,
            duration: 30.0
        )
        let zeroDurationPhoto = PhotoAssetItem(
            id: "photo-zero",
            creationDate: makeDate(year: 2024, month: 10, day: 1),
            mediaType: .photo,
            duration: 0
        )

        let input = [shortVideo, zeroDurationPhoto, mediumVideoOlder, longVideo, mediumVideoNewer]
        let sorted = MediaSortOption.sort(input, by: .duration)

        XCTAssertEqual(
            sorted.map(\.id),
            ["video-long", "video-medium-new", "video-medium-old", "video-short", "photo-zero"]
        )
    }

    func testGroupByDateGroupsByCalendarDayAndHandlesNilCreationDate() {
        let dayOneMorning = PhotoAssetItem(
            id: "day1-am",
            creationDate: makeDate(year: 2025, month: 4, day: 10, hour: 9, minute: 15),
            mediaType: .photo
        )
        let dayOneEvening = PhotoAssetItem(
            id: "day1-pm",
            creationDate: makeDate(year: 2025, month: 4, day: 10, hour: 21, minute: 45),
            mediaType: .video,
            duration: 8
        )
        let dayTwo = PhotoAssetItem(
            id: "day2",
            creationDate: makeDate(year: 2025, month: 4, day: 11, hour: 14, minute: 0),
            mediaType: .photo
        )
        let unknownOne = PhotoAssetItem(
            id: "unknown-1",
            creationDate: nil,
            mediaType: .photo
        )
        let unknownTwo = PhotoAssetItem(
            id: "unknown-2",
            creationDate: nil,
            mediaType: .video,
            duration: 3
        )

        let sections = MediaSortOption.groupByDate([dayOneMorning, unknownOne, dayOneEvening, dayTwo, unknownTwo])

        XCTAssertEqual(sections.count, 3)

        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateStyle = .long
        formatter.timeStyle = .none

        let expectedDayOneTitle = formatter.string(from: calendar.startOfDay(for: dayOneMorning.creationDate!))
        let expectedDayTwoTitle = formatter.string(from: calendar.startOfDay(for: dayTwo.creationDate!))

        XCTAssertEqual(sections[0].title, expectedDayOneTitle)
        XCTAssertEqual(sections[0].items.map(\.id), ["day1-am", "day1-pm"])

        XCTAssertEqual(sections[1].id, "unknown")
        XCTAssertEqual(sections[1].title, "Unknown Date")
        XCTAssertEqual(sections[1].items.map(\.id), ["unknown-1", "unknown-2"])

        XCTAssertEqual(sections[2].title, expectedDayTwoTitle)
        XCTAssertEqual(sections[2].items.map(\.id), ["day2"])
    }
}
