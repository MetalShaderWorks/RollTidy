import SwiftUI

/// Stage 1 Step 7 3-pane workspace with live Apple Photos sync, Unorganized view, Review Queue, filter, viewer, and Albums.
struct WorkspaceView: View {
    @Environment(PhotoLibraryService.self) private var photoLibrary
    @Environment(ThumbnailCache.self) private var thumbnailCache
    @Environment(MockActionFeedback.self) private var feedback
    @Environment(\.openWindow) private var openWindow

    @State private var selectedDestination: SidebarDestination = .inbox(.unorganized)
    @State private var selectedFilter: MediaFilterOption = .all
    @State private var selectedViewMode: WorkspaceViewMode = .grid
    @State private var selectedSort: MediaSortOption = .dateTaken
    @State private var searchText = ""
    @State private var selectedAssetIDs: Set<String> = []
    @State private var isShowingNewAlbumSheet = false
    @State private var addSelectionOnNewAlbum = false
    @State private var newAlbumInitialTitle = ""

    private var liveUnorganizedCount: Int? {
        photoLibrary.authorizationState.isAuthorized ? photoLibrary.unorganizedCount : nil
    }

    private var liveReviewQueueCount: Int? {
        photoLibrary.authorizationState.isAuthorized ? photoLibrary.reviewQueueCount : nil
    }

    private var liveAlbums: [PhotoAlbumItem]? {
        photoLibrary.authorizationState.isAuthorized ? photoLibrary.albums : nil
    }

    private var filteredUnorganizedItems: [PhotoAssetItem] {
        let filtered = MediaFilterOption.filter(photoLibrary.unorganizedItems, by: selectedFilter)
        let searched = MediaSearchMatcher.filter(filtered, query: searchText) { photoLibrary.isFlagged($0) }
        return MediaSortOption.sort(searched, by: selectedSort)
    }

    private var filteredReviewQueueItems: [PhotoAssetItem] {
        let filtered = MediaFilterOption.filter(photoLibrary.reviewQueueItems, by: selectedFilter)
        let searched = MediaSearchMatcher.filter(filtered, query: searchText) { _ in true }
        return MediaSortOption.sort(searched, by: selectedSort)
    }

    private var filteredAlbumItems: [PhotoAssetItem] {
        let filtered = MediaFilterOption.filter(photoLibrary.selectedAlbumItems, by: selectedFilter)
        let searched = MediaSearchMatcher.filter(filtered, query: searchText) { photoLibrary.isFlagged($0) }
        return MediaSortOption.sort(searched, by: selectedSort)
    }

    private var activeSortedItems: [PhotoAssetItem] {
        switch selectedDestination {
        case .inbox(.unorganized):
            return filteredUnorganizedItems
        case .inbox(.reviewQueue):
            return filteredReviewQueueItems
        case .album:
            return filteredAlbumItems
        }
    }

    private var filteredUnorganizedDateRange: String {
        let hasSearch = !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        guard selectedFilter != .all || hasSearch else { return photoLibrary.dateRangeLabel }
        return UnorganizedAssetFetcher.formatDateRange(
            dates: filteredUnorganizedItems.compactMap(\.creationDate)
        )
    }

    private var footerVisibleCount: Int? {
        guard photoLibrary.authorizationState.isAuthorized else { return nil }
        switch selectedDestination {
        case .inbox(.unorganized):
            return filteredUnorganizedItems.count
        case .inbox(.reviewQueue):
            return filteredReviewQueueItems.count
        case .album:
            return filteredAlbumItems.count
        }
    }

    private var suggestedEventAlbumName: String {
        let activeItems: [PhotoAssetItem]
        switch selectedDestination {
        case .inbox(.unorganized):
            activeItems = filteredUnorganizedItems
        case .inbox(.reviewQueue):
            activeItems = filteredReviewQueueItems
        case .album:
            activeItems = filteredAlbumItems
        }

        let selectedDates = activeItems
            .filter { selectedAssetIDs.contains($0.id) }
            .compactMap(\.creationDate)

        if let minDate = selectedDates.min(), let maxDate = selectedDates.max() {
            let calendar = Calendar.current
            if calendar.isDate(minDate, equalTo: maxDate, toGranularity: .month) {
                let formatter = DateFormatter()
                formatter.dateFormat = "MMMM yyyy"
                return "Event • \(formatter.string(from: minDate))"
            }
            return UnorganizedAssetFetcher.formatDateRange(dates: selectedDates)
        }

        return "New Event Album"
    }

    private var allSelectedFlagged: Bool {
        !selectedAssetIDs.isEmpty && selectedAssetIDs.allSatisfy { photoLibrary.isFlagged($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            WorkspaceToolbarBar(
                searchText: $searchText,
                isLiveSyncActive: photoLibrary.isLiveSyncActive,
                authorizationState: photoLibrary.authorizationState,
                selectedFilter: selectedFilter,
                onSelectFilter: { filter in
                    selectedFilter = filter
                    selectedAssetIDs.removeAll()
                },
                selectedViewMode: selectedViewMode,
                onSelectViewMode: { mode in
                    selectedViewMode = mode
                },
                selectedSort: selectedSort,
                onSelectSort: { sort in
                    selectedSort = sort
                }
            )

            Divider()

            HStack(spacing: 0) {
                SidebarView(
                    unorganizedCount: liveUnorganizedCount,
                    reviewQueueCount: liveReviewQueueCount,
                    albums: liveAlbums,
                    selectedDestination: selectedDestination,
                    onSelectDestination: { destination in
                        selectedDestination = destination
                        selectedAssetIDs.removeAll()
                        if case .album(let albumID) = destination {
                            Task {
                                await photoLibrary.loadAlbumAssets(for: albumID)
                            }
                        }
                    },
                    onNewAlbum: {
                        newAlbumInitialTitle = ""
                        addSelectionOnNewAlbum = false
                        isShowingNewAlbumSheet = true
                    }
                )
                .frame(width: 240)

                Divider()

                centerContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()

                QuickTriageInspectorView(
                    selectedCount: selectedAssetIDs.isEmpty ? nil : selectedAssetIDs.count,
                    onKeep: selectedAssetIDs.isEmpty ? nil : { keepSelected() },
                    onTrash: selectedAssetIDs.isEmpty ? nil : { trashSelected() },
                    albums: liveAlbums,
                    onMoveToAlbum: { albumID in
                        moveSelected(toAlbum: albumID)
                    },
                    onCreateNewAlbum: {
                        newAlbumInitialTitle = ""
                        addSelectionOnNewAlbum = !selectedAssetIDs.isEmpty
                        isShowingNewAlbumSheet = true
                    },
                    suggestedAlbumName: suggestedEventAlbumName,
                    onCreateEventAlbum: {
                        newAlbumInitialTitle = suggestedEventAlbumName
                        addSelectionOnNewAlbum = !selectedAssetIDs.isEmpty
                        isShowingNewAlbumSheet = true
                    }
                )
                .frame(width: 290)
            }

            StatusFooterView(
                isLiveSyncActive: photoLibrary.isLiveSyncActive,
                unorganizedCount: footerVisibleCount
            )
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .notImplementedBanner()
        .sheet(isPresented: $isShowingNewAlbumSheet) {
            NewAlbumSheet(
                initialTitle: newAlbumInitialTitle,
                selectedCount: addSelectionOnNewAlbum ? selectedAssetIDs.count : 0,
                onCreate: { title in
                    createAlbum(title: title)
                },
                onCancel: {
                    isShowingNewAlbumSheet = false
                }
            )
        }
    }

    @ViewBuilder
    private var centerContent: some View {
        if !photoLibrary.authorizationState.isAuthorized {
            PhotosPermissionView(
                state: photoLibrary.authorizationState,
                onRequestAccess: {
                    Task {
                        await photoLibrary.requestAuthorization()
                    }
                }
            )
        } else {
            switch selectedViewMode {
            case .grid:
                gridModeContent
            case .details:
                MediaDetailsListView(
                    items: activeSortedItems,
                    selectedIDs: $selectedAssetIDs,
                    isFlagged: { photoLibrary.isFlagged($0) },
                    thumbnailLoader: { id, size in
                        await thumbnailCache.thumbnail(for: id, targetSize: size)
                    },
                    onOpenItem: { item in
                        openWindow(value: item)
                    }
                )
            case .sideBySide:
                let comparedItems = activeSortedItems.filter { selectedAssetIDs.contains($0.id) }
                MediaSideBySideView(
                    selectedItems: comparedItems,
                    onOpenItem: { item in
                        openWindow(value: item)
                    }
                )
            case .groupedByDate:
                MediaDateGroupedGridView(
                    items: activeSortedItems,
                    selectedIDs: $selectedAssetIDs
                ) { item in
                    mediaCard(for: item, isFlagged: photoLibrary.isFlagged(item.id))
                }
            }
        }
    }

    @ViewBuilder
    private var gridModeContent: some View {
        switch selectedDestination {
            case .inbox(.unorganized):
                UnorganizedGridView(
                    items: filteredUnorganizedItems,
                    dateRangeLabel: filteredUnorganizedDateRange,
                    isLoading: photoLibrary.isLoading,
                    selectedCount: selectedAssetIDs.count,
                    activeFilter: selectedFilter,
                    selectedIDs: $selectedAssetIDs,
                    searchQuery: searchText,
                    allSelectedFlagged: allSelectedFlagged,
                    onFlagSelected: {
                        photoLibrary.flagForReview(Array(selectedAssetIDs))
                        selectedAssetIDs.removeAll()
                    },
                    onUnflagSelected: {
                        photoLibrary.removeFromReview(Array(selectedAssetIDs))
                        selectedAssetIDs.removeAll()
                    },
                    onClearSelection: {
                        selectedAssetIDs.removeAll()
                    }
                ) { item in
                    mediaCard(for: item, isFlagged: photoLibrary.isFlagged(item.id))
                }

            case .inbox(.reviewQueue):
                ReviewQueueView(
                    items: filteredReviewQueueItems,
                    selectedCount: selectedAssetIDs.count,
                    isLoading: photoLibrary.isLoading,
                    activeFilter: selectedFilter,
                    selectedIDs: $selectedAssetIDs,
                    searchQuery: searchText,
                    onKeepSelected: {
                        keepSelected()
                    },
                    onTrashSelected: {
                        trashSelected()
                    },
                    onArchiveSelected: {
                        feedback.trigger("Quick Triage: Archive")
                    },
                    onClearSelection: {
                        selectedAssetIDs.removeAll()
                    }
                ) { item in
                    mediaCard(for: item, isFlagged: true)
                }

            case .album(let albumID):
                let albumTitle = photoLibrary.albums.first(where: { $0.id == albumID })?.title ?? "Album"
                AlbumGridView(
                    albumTitle: albumTitle,
                    items: filteredAlbumItems,
                    isLoading: photoLibrary.isLoading,
                    selectedCount: selectedAssetIDs.count,
                    activeFilter: selectedFilter,
                    selectedIDs: $selectedAssetIDs,
                    searchQuery: searchText,
                    allSelectedFlagged: allSelectedFlagged,
                    onFlagSelected: {
                        photoLibrary.flagForReview(Array(selectedAssetIDs))
                        selectedAssetIDs.removeAll()
                    },
                    onUnflagSelected: {
                        photoLibrary.removeFromReview(Array(selectedAssetIDs))
                        selectedAssetIDs.removeAll()
                    },
                    onClearSelection: {
                        selectedAssetIDs.removeAll()
                    }
                ) { item in
                    mediaCard(for: item, isFlagged: photoLibrary.isFlagged(item.id))
                }
        }
    }

    private func mediaCard(for item: PhotoAssetItem, isFlagged: Bool) -> some View {
        LiveMediaThumbnailCard(
            item: item,
            isSelected: selectedAssetIDs.contains(item.id),
            isFlagged: isFlagged,
            thumbnailLoader: { id, size in
                await thumbnailCache.thumbnail(for: id, targetSize: size)
            },
            onTap: {
                openWindow(value: item)
            },
            onToggleSelection: {
                toggleSelection(for: item.id)
            }
        )
        .marqueeSelectable(id: item.id)
    }

    private func toggleSelection(for id: String) {
        if selectedAssetIDs.contains(id) {
            selectedAssetIDs.remove(id)
        } else {
            selectedAssetIDs.insert(id)
        }
    }

    private func keepSelected() {
        let ids = Array(selectedAssetIDs)
        guard !ids.isEmpty else { return }
        if case .inbox(.reviewQueue) = selectedDestination {
            photoLibrary.removeFromReview(ids)
        }
        selectedAssetIDs.removeAll()
    }

    private func trashSelected() {
        let ids = Array(selectedAssetIDs)
        guard !ids.isEmpty else { return }
        Task {
            do {
                try await photoLibrary.trashAssets(ids)
                selectedAssetIDs.removeAll()
            } catch {
                feedback.trigger("Trash Failed: \(error.localizedDescription)")
            }
        }
    }

    private func moveSelected(toAlbum albumID: String) {
        let ids = Array(selectedAssetIDs)
        guard !ids.isEmpty else {
            feedback.trigger("Select items first to move to album")
            return
        }
        Task {
            do {
                try await photoLibrary.addAssets(ids, toAlbum: albumID)
                selectedAssetIDs.removeAll()
            } catch {
                feedback.trigger("Move to Album Failed: \(error.localizedDescription)")
            }
        }
    }

    private func createAlbum(title: String) {
        let assetIDs = addSelectionOnNewAlbum ? Array(selectedAssetIDs) : []
        isShowingNewAlbumSheet = false
        Task {
            do {
                let newAlbumID = try await photoLibrary.createAlbum(title: title, addingAssetIDs: assetIDs)
                if !assetIDs.isEmpty {
                    selectedAssetIDs.removeAll()
                }
                selectedDestination = .album(newAlbumID)
                await photoLibrary.loadAlbumAssets(for: newAlbumID)
            } catch {
                feedback.trigger("Create Album Failed: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    WorkspaceView()
        .environment(PhotoLibraryService())
        .environment(ThumbnailCache())
        .environment(MockActionFeedback())
        .frame(width: 1360, height: 840)
}
