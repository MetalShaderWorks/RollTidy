import XCTest
@testable import RollTidy

final class PhotoAlbumItemTests: XCTestCase {
    func testSortAlbumsPlacesFavoritesFirstAndSortsRemainingCaseInsensitively() {
        let albums = [
            PhotoAlbumItem(id: "z", title: "zoo", assetCount: 4, isFavorites: false),
            PhotoAlbumItem(id: "b", title: "Beach", assetCount: 12, isFavorites: false),
            PhotoAlbumItem(id: "fav", title: "Favorites", assetCount: 8, isFavorites: true),
            PhotoAlbumItem(id: "a", title: "apple picking", assetCount: 3, isFavorites: false)
        ]

        let sorted = PhotoAlbumItem.sortAlbums(albums)

        XCTAssertEqual(sorted.map(\.id), ["fav", "a", "b", "z"])
    }

    func testSystemImageMatchesFavoritesStatus() {
        let favorites = PhotoAlbumItem(id: "fav", title: "Favorites", assetCount: 10, isFavorites: true)
        let regular = PhotoAlbumItem(id: "trip", title: "Trip", assetCount: 5, isFavorites: false)

        XCTAssertEqual(favorites.systemImage, "star.fill")
        XCTAssertEqual(regular.systemImage, "photo.on.rectangle")
    }

    func testSidebarDestinationHashableEquality() {
        XCTAssertEqual(SidebarDestination.inbox(.unorganized), SidebarDestination.inbox(.unorganized))
        XCTAssertEqual(SidebarDestination.inbox(.reviewQueue), SidebarDestination.inbox(.reviewQueue))
        XCTAssertEqual(SidebarDestination.album("id-1"), SidebarDestination.album("id-1"))

        XCTAssertNotEqual(SidebarDestination.inbox(.unorganized), SidebarDestination.inbox(.reviewQueue))
        XCTAssertNotEqual(SidebarDestination.album("id-1"), SidebarDestination.album("id-2"))
        XCTAssertNotEqual(SidebarDestination.inbox(.unorganized), SidebarDestination.album("id-1"))

        let destinations: Set<SidebarDestination> = [
            .inbox(.unorganized),
            .inbox(.unorganized),
            .inbox(.reviewQueue),
            .album("id-1"),
            .album("id-1")
        ]
        XCTAssertEqual(destinations.count, 3)
    }
}
