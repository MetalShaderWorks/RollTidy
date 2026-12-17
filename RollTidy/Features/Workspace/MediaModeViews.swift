import AppKit
import SwiftUI

// MARK: - Details List View

struct MediaDetailsListView: View {
    let items: [PhotoAssetItem]
    @Binding var selectedIDs: Set<String>
    let isFlagged: (String) -> Bool
    let thumbnailLoader: (String, CGSize) async -> NSImage?
    let onOpenItem: (PhotoAssetItem) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 4) {
                ForEach(items) { item in
                    MediaDetailsRow(
                        item: item,
                        isSelected: selectedIDs.contains(item.id),
                        isFlagged: isFlagged(item.id),
                        thumbnailLoader: thumbnailLoader,
                        onToggleSelection: { toggleSelection(for: item.id) },
                        onOpen: { onOpenItem(item) }
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func toggleSelection(for id: String) {
        if selectedIDs.contains(id) {
            selectedIDs.remove(id)
        } else {
            selectedIDs.insert(id)
        }
    }
}

private struct MediaDetailsRow: View {
    let item: PhotoAssetItem
    let isSelected: Bool
    let isFlagged: Bool
    let thumbnailLoader: (String, CGSize) async -> NSImage?
    let onToggleSelection: () -> Void
    let onOpen: () -> Void

    @State private var thumbnail: NSImage?
    @State private var isHovering = false

    private static let thumbnailSize = CGSize(width: 104, height: 104)

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggleSelection) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
                    .frame(width: 24, height: 24)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isSelected ? "Deselect item" : "Select item")

            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color.secondary.opacity(0.12))
                .frame(width: 52, height: 52)
                .overlay {
                    if let thumbnail {
                        Image(nsImage: thumbnail)
                            .resizable()
                            .scaledToFill()
                    } else {
                        Image(systemName: item.isVideo ? "video" : "photo")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(formattedDate(item.creationDate))
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)

                Text(mediaTypeLabel(for: item))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if isFlagged {
                Image(systemName: "flag.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.orange)
                    .accessibilityLabel("Flagged")
            }

            Button("Open", action: onOpen)
                .buttonStyle(.bordered)
                .controlSize(.small)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(rowBackground)
        )
        .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .onTapGesture(perform: onOpen)
        .onHover { hovering in
            isHovering = hovering
        }
        .task(id: item.id) {
            thumbnail = nil
            let loaded = await thumbnailLoader(item.localIdentifier, Self.thumbnailSize)
            if !Task.isCancelled {
                thumbnail = loaded
            }
        }
    }

    private var rowBackground: Color {
        if isSelected {
            return Color.accentColor.opacity(0.12)
        }
        if isHovering {
            return Color.secondary.opacity(0.08)
        }
        return Color.clear
    }
}

// MARK: - Side-by-Side View

struct MediaSideBySideView: View {
    let selectedItems: [PhotoAssetItem]
    let onOpenItem: (PhotoAssetItem) -> Void

    var body: some View {
        if selectedItems.count < 2 {
            ContentUnavailableView(
                "Select 2 Items to Compare",
                systemImage: "rectangle.split.2x1",
                description: Text("Use Cmd-click, the selection circle, or drag-select to pick two photos or videos for side-by-side comparison.")
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            let pair = Array(selectedItems.prefix(2))
            HStack(spacing: 16) {
                ForEach(pair) { item in
                    SideBySideComparisonPane(item: item, onOpenItem: { onOpenItem(item) })
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct SideBySideComparisonPane: View {
    let item: PhotoAssetItem
    let onOpenItem: () -> Void

    @State private var fullImage: NSImage?
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.secondary.opacity(0.08))

                if let fullImage {
                    Image(nsImage: fullImage)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .padding(8)
                } else if isLoading {
                    ProgressView()
                        .controlSize(.regular)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: item.isVideo ? "video.fill" : "photo")
                            .font(.system(size: 36, weight: .medium))
                            .foregroundStyle(.secondary)
                        Text(mediaTypeLabel(for: item))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                if item.isVideo {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            if let duration = item.formattedDuration {
                                Label(duration, systemImage: "video.fill")
                                    .font(.caption.weight(.semibold).monospacedDigit())
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(.black.opacity(0.6), in: Capsule())
                            }

                            Button {
                                onOpenItem()
                            } label: {
                                Label("Play in Window", systemImage: "play.fill")
                                    .font(.caption.weight(.semibold))
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                        .padding(14)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(formattedDate(item.creationDate))
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)

                    Text(mediaTypeLabel(for: item))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button("Open Window", action: onOpenItem)
                    .buttonStyle(.bordered)
                    .controlSize(.small)
            }
            .padding(.horizontal, 4)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.secondary.opacity(0.18), lineWidth: 1)
        )
        .task(id: item.id) {
            fullImage = nil
            isLoading = true
            let loaded = await MediaPreviewLoader.loadFullImage(for: item.localIdentifier)
            if !Task.isCancelled {
                fullImage = loaded
                isLoading = false
            }
        }
    }
}

// MARK: - Date-Grouped Grid View

struct MediaDateGroupedGridView<CardContent: View>: View {
    let items: [PhotoAssetItem]
    @Binding var selectedIDs: Set<String>
    @ViewBuilder let cardBuilder: (PhotoAssetItem) -> CardContent

    @State private var collapsedSectionIDs: Set<String> = []

    private let columns = [
        GridItem(.adaptive(minimum: 135, maximum: 170), spacing: 10)
    ]

    var body: some View {
        let sections = MediaSortOption.groupByDate(items)

        ScrollView {
            MarqueeSelectionContainer(selectedIDs: $selectedIDs) {
                LazyVStack(alignment: .leading, spacing: 16) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            dateSectionHeader(for: section)

                            if !collapsedSectionIDs.contains(section.id) {
                                LazyVGrid(columns: columns, spacing: 10) {
                                    ForEach(section.items) { item in
                                        cardBuilder(item)
                                            .marqueeSelectable(id: item.id)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func dateSectionHeader(for section: MediaDateSection) -> some View {
        let sectionIDs = Set(section.items.map(\.id))
        let allSelected = !sectionIDs.isEmpty && sectionIDs.isSubset(of: selectedIDs)
        let someSelected = !allSelected && !sectionIDs.isDisjoint(with: selectedIDs)
        let isCollapsed = collapsedSectionIDs.contains(section.id)

        return HStack(spacing: 8) {
            Button {
                toggleSectionSelection(sectionIDs, allSelected: allSelected)
            } label: {
                Image(systemName: checkboxSymbol(allSelected: allSelected, someSelected: someSelected))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(allSelected || someSelected ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(allSelected ? "Deselect \(section.title)" : "Select all in \(section.title)")

            Text(section.title)
                .font(.subheadline.weight(.semibold))

            Text("\(section.items.count)")
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.12), in: Capsule())

            Spacer()

            Button {
                toggleCollapsed(section.id)
            } label: {
                Image(systemName: isCollapsed ? "chevron.right" : "chevron.down")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(width: 20, height: 20)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isCollapsed ? "Expand \(section.title)" : "Collapse \(section.title)")
        }
        .padding(.vertical, 4)
    }

    private func checkboxSymbol(allSelected: Bool, someSelected: Bool) -> String {
        if allSelected {
            return "checkmark.square.fill"
        }
        if someSelected {
            return "minus.square.fill"
        }
        return "square"
    }

    private func toggleSectionSelection(_ sectionIDs: Set<String>, allSelected: Bool) {
        if allSelected {
            selectedIDs.subtract(sectionIDs)
        } else {
            selectedIDs.formUnion(sectionIDs)
        }
    }

    private func toggleCollapsed(_ sectionID: String) {
        if collapsedSectionIDs.contains(sectionID) {
            collapsedSectionIDs.remove(sectionID)
        } else {
            collapsedSectionIDs.insert(sectionID)
        }
    }
}

// MARK: - Shared Formatting Helpers

private func formattedDate(_ date: Date?) -> String {
    guard let date else { return "Unknown Date" }
    return date.formatted(date: .abbreviated, time: .shortened)
}

private func mediaTypeLabel(for item: PhotoAssetItem) -> String {
    if item.isVideo {
        if let duration = item.formattedDuration {
            return "Video • \(duration)"
        }
        return "Video"
    }
    if item.isLivePhoto {
        return "Live Photo"
    }
    return "Photo"
}
