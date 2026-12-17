import SwiftUI

struct UnorganizedGridView<CardContent: View>: View {
    let items: [PhotoAssetItem]
    let dateRangeLabel: String
    let isLoading: Bool
    var selectedCount: Int = 0
    var activeFilter: MediaFilterOption = .all
    var selectedIDs: Binding<Set<String>>? = nil
    var searchQuery: String = ""
    var allSelectedFlagged: Bool = false
    var onFlagSelected: (() -> Void)? = nil
    var onUnflagSelected: (() -> Void)? = nil
    var onClearSelection: (() -> Void)? = nil
    @ViewBuilder let cardBuilder: (PhotoAssetItem) -> CardContent

    private let columns = [
        GridItem(.adaptive(minimum: 135, maximum: 170), spacing: 10)
    ]

    init(
        items: [PhotoAssetItem],
        dateRangeLabel: String,
        isLoading: Bool,
        selectedCount: Int = 0,
        activeFilter: MediaFilterOption = .all,
        selectedIDs: Binding<Set<String>>? = nil,
        searchQuery: String = "",
        allSelectedFlagged: Bool = false,
        onFlagSelected: (() -> Void)? = nil,
        onUnflagSelected: (() -> Void)? = nil,
        onClearSelection: (() -> Void)? = nil,
        @ViewBuilder cardBuilder: @escaping (PhotoAssetItem) -> CardContent
    ) {
        self.items = items
        self.dateRangeLabel = dateRangeLabel
        self.isLoading = isLoading
        self.selectedCount = selectedCount
        self.activeFilter = activeFilter
        self.selectedIDs = selectedIDs
        self.searchQuery = searchQuery
        self.allSelectedFlagged = allSelectedFlagged
        self.onFlagSelected = onFlagSelected
        self.onUnflagSelected = onUnflagSelected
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
                Text("Unorganized Media")
                    .font(.title2.bold())

                Text(subtitleText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if selectedCount > 0 {
                selectionActionBar
            }

            if isLoading && !items.isEmpty {
                ProgressView()
                    .controlSize(.small)
            }
        }
    }

    private var selectionActionBar: some View {
        HStack(spacing: 8) {
            Text("\(selectedCount) selected")
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .monospacedDigit()

            if allSelectedFlagged {
                Button {
                    onUnflagSelected?()
                } label: {
                    Label("Unflag", systemImage: "flag.slash")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            } else {
                Button {
                    onFlagSelected?()
                } label: {
                    Label("Flag for Review", systemImage: "flag.fill")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }

            Button("Clear") {
                onClearSelection?()
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.6), in: Capsule())
        .overlay(
            Capsule()
                .strokeBorder(.quaternary, lineWidth: 1)
        )
    }

    @ViewBuilder
    private var contentView: some View {
        if isLoading && items.isEmpty {
            VStack(spacing: 10) {
                ProgressView()
                Text("Loading Unorganized Media…")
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
                    activeFilter == .all ? "All Caught Up" : activeFilter.emptyStateTitle,
                    systemImage: activeFilter == .all ? "checkmark.circle" : "line.3.horizontal.decrease.circle",
                    description: Text(
                        activeFilter == .all
                            ? "There are no unorganized photos or videos waiting in your inbox."
                            : "No unorganized items match the selected filter."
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

    private var subtitleText: String {
        let countText = "\(items.count.formatted(.number)) items"
        if dateRangeLabel.isEmpty {
            return countText
        }
        return "\(countText) • \(dateRangeLabel)"
    }
}

#Preview {
    UnorganizedGridView(
        items: [
            PhotoAssetItem(id: "1", creationDate: .now, mediaType: .photo),
            PhotoAssetItem(id: "2", creationDate: .now, mediaType: .video, duration: 24)
        ],
        dateRangeLabel: "Oct 12 – Oct 24, 2026",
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
    .frame(width: 640, height: 420)
}
