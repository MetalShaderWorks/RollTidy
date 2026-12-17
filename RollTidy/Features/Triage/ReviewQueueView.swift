import SwiftUI

struct ReviewQueueView<CardContent: View>: View {
    let items: [PhotoAssetItem]
    let selectedCount: Int
    let isLoading: Bool
    var activeFilter: MediaFilterOption = .all
    var selectedIDs: Binding<Set<String>>? = nil
    var searchQuery: String = ""
    let onKeepSelected: () -> Void
    let onTrashSelected: () -> Void
    let onArchiveSelected: () -> Void
    let onClearSelection: () -> Void
    @ViewBuilder let cardBuilder: (PhotoAssetItem) -> CardContent

    private let columns = [
        GridItem(.adaptive(minimum: 135, maximum: 170), spacing: 10)
    ]

    init(
        items: [PhotoAssetItem],
        selectedCount: Int = 0,
        isLoading: Bool = false,
        activeFilter: MediaFilterOption = .all,
        selectedIDs: Binding<Set<String>>? = nil,
        searchQuery: String = "",
        onKeepSelected: @escaping () -> Void = {},
        onTrashSelected: @escaping () -> Void = {},
        onArchiveSelected: @escaping () -> Void = {},
        onClearSelection: @escaping () -> Void = {},
        @ViewBuilder cardBuilder: @escaping (PhotoAssetItem) -> CardContent
    ) {
        self.items = items
        self.selectedCount = selectedCount
        self.isLoading = isLoading
        self.activeFilter = activeFilter
        self.selectedIDs = selectedIDs
        self.searchQuery = searchQuery
        self.onKeepSelected = onKeepSelected
        self.onTrashSelected = onTrashSelected
        self.onArchiveSelected = onArchiveSelected
        self.onClearSelection = onClearSelection
        self.cardBuilder = cardBuilder
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerView
                .padding(.horizontal, 16)
                .padding(.top, 14)

            contentView
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private var headerView: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Review Queue")
                    .font(.title2.bold())

                Text("\(items.count.formatted(.number)) flagged for a second look")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if isLoading && !items.isEmpty {
                ProgressView()
                    .controlSize(.small)
            }

            actionBar
        }
    }

    private var actionBar: some View {
        HStack(spacing: 8) {
            if selectedCount > 0 {
                Text("\(selectedCount) selected")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            Button {
                onKeepSelected()
            } label: {
                Label("Keep", systemImage: "checkmark")
                    .font(.caption.weight(.medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(selectedCount == 0)

            Button(role: .destructive) {
                onTrashSelected()
            } label: {
                Label("Trash", systemImage: "trash")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(selectedCount > 0 ? .red : .secondary)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(selectedCount == 0)

            Button {
                onArchiveSelected()
            } label: {
                Label("Archive", systemImage: "archivebox")
                    .font(.caption.weight(.medium))
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(selectedCount == 0)

            Button("Clear") {
                onClearSelection()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(selectedCount == 0)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        if isLoading && items.isEmpty {
            VStack(spacing: 10) {
                ProgressView()
                Text("Loading Review Queue…")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if items.isEmpty {
            let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedQuery.isEmpty {
                ContentUnavailableView(
                    "No Results for \"\(trimmedQuery)\"",
                    systemImage: "magnifyingglass",
                    description: Text("Try a different search term or clear the search filter.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ContentUnavailableView(
                    activeFilter == .all ? "No Items in Review Queue" : activeFilter.emptyStateTitle,
                    systemImage: activeFilter == .all ? "eye" : "line.3.horizontal.decrease.circle",
                    description: Text(
                        activeFilter == .all
                            ? "Items you flag from Unorganized will appear here for a second look."
                            : "No flagged items match the selected filter."
                    )
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else {
            GeometryReader { scrollProxy in
                ScrollView {
                    if let selectedIDs {
                        MarqueeSelectionContainer(selectedIDs: selectedIDs) {
                            gridContent
                        }
                        .frame(minHeight: scrollProxy.size.height, alignment: .topLeading)
                    } else {
                        gridContent
                    }
                }
            }
        }
    }

    private var gridContent: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(items) { item in
                cardBuilder(item)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 20)
    }
}

#Preview {
    ReviewQueueView(
        items: [
            PhotoAssetItem(id: "1", creationDate: .now, mediaType: .photo),
            PhotoAssetItem(id: "2", creationDate: .now, mediaType: .video, duration: 24)
        ],
        selectedCount: 1,
        isLoading: false
    ) { item in
        RoundedRectangle(cornerRadius: 8, style: .continuous)
            .fill(Color.secondary.opacity(0.15))
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                Text(item.isVideo ? "Video" : "Photo")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
    }
    .frame(width: 680, height: 420)
}
