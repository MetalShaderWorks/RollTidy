import SwiftUI

/// Right-hand inspector panel for Stage 1 Step 1 static mock UI.
struct QuickTriageInspectorView: View {
    @Environment(MockActionFeedback.self) private var feedback
    var selectedCount: Int? = nil
    var onKeep: (() -> Void)? = nil
    var onTrash: (() -> Void)? = nil
    var albums: [PhotoAlbumItem]? = nil
    var onMoveToAlbum: ((String) -> Void)? = nil
    var onCreateNewAlbum: (() -> Void)? = nil
    var suggestedAlbumName: String? = nil
    var onCreateEventAlbum: (() -> Void)? = nil

    private let previewColumns = Array(
        repeating: GridItem(.flexible(), spacing: 6),
        count: 4
    )

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                headerSection
                if AppFeatureFlags.showUnimplementedUI {
                    previewCollage
                }
                Divider()
                albumActionsSection
                Divider()
                if AppFeatureFlags.showUnimplementedUI {
                    tagSection
                    Divider()
                }
                quickTriageActionsSection
                Spacer(minLength: 8)
                footerSection
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.background)
    }

    // MARK: - Sections

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Quick Triage")
                .font(.headline)
            Text(selectionSummaryText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var selectionSummaryText: String {
        if AppFeatureFlags.showUnimplementedUI {
            return MockWorkspaceData.selectionSummary
        }
        let count = selectedCount ?? 0
        return count == 0 ? "No items selected" : "\(count) item(s) selected"
    }

    private var previewCollage: some View {
        LazyVGrid(columns: previewColumns, spacing: 6) {
            ForEach(MockWorkspaceData.previewSelectedItems) { item in
                ZStack(alignment: .bottomTrailing) {
                    LinearGradient(
                        colors: item.palette,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .overlay {
                        Image(systemName: item.sfSymbol)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(.white.opacity(0.45))
                    }

                    if item.isVideo {
                        badgeIcon("video.fill")
                    } else if item.isLivePhoto {
                        badgeIcon("livephoto")
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(.white.opacity(0.15), lineWidth: 0.5)
                )
            }
        }
    }

    private var albumActionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Menu {
                if let albums {
                    ForEach(albums.filter { !$0.isFavorites }) { album in
                        Button(album.title) {
                            if (selectedCount ?? 0) > 0 {
                                if let onMoveToAlbum {
                                    onMoveToAlbum(album.id)
                                } else {
                                    feedback.trigger("Move to Album: \(album.title)")
                                }
                            } else {
                                feedback.trigger("Select items first to move to \(album.title)")
                            }
                        }
                    }
                } else {
                    ForEach(MockWorkspaceData.destinationAlbums, id: \.self) { album in
                        Button(album) {
                            feedback.trigger("Move to Album: \(album)")
                        }
                    }
                }
                Divider()
                Button("Create New...") {
                    if let onCreateNewAlbum {
                        onCreateNewAlbum()
                    } else {
                        feedback.trigger("Move to Album: Create New...")
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "folder.badge.plus")
                    Text("Move to Album")
                        .fontWeight(.medium)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(.quaternary.opacity(0.6), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .strokeBorder(.quaternary, lineWidth: 1)
                )
            }
            .menuStyle(.borderlessButton)

            VStack(spacing: 4) {
                Button {
                    if let onCreateEventAlbum {
                        onCreateEventAlbum()
                    } else {
                        feedback.trigger("Create Event Album")
                    }
                } label: {
                    Label("Create Event Album", systemImage: "calendar")
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.regular)

                Text(suggestedAlbumName ?? MockWorkspaceData.suggestedEventAlbumName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
        }
    }

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Tag / Keyword")
                .font(.subheadline.weight(.semibold))

            TagFlowLayout(spacing: 6) {
                ForEach(MockWorkspaceData.quickTags, id: \.self) { tag in
                    Button {
                        feedback.trigger("Tag: \(tag)")
                    } label: {
                        Text(tag)
                            .font(.caption.weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(.quaternary.opacity(0.7), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    feedback.trigger("Add Tag")
                } label: {
                    Text("+ Add Tag")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(
                            Capsule()
                                .strokeBorder(.quaternary, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var quickTriageActionsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Quick Triage")
                .font(.subheadline.weight(.semibold))

            HStack(spacing: 8) {
                triageActionButton(title: "Keep", systemImage: "checkmark", tint: .green, action: onKeep)
                triageActionButton(title: "Trash", systemImage: "trash", tint: .red, action: onTrash)
                if AppFeatureFlags.showUnimplementedUI {
                    triageActionButton(title: "Archive", systemImage: "archivebox", tint: .secondary)
                }
            }
        }
    }

    private var footerSection: some View {
        Text(AppFeatureFlags.showUnimplementedUI ? MockWorkspaceData.selectionFooter : "Directly modifies Apple Photos")
            .font(.caption)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: - Helpers

    private func badgeIcon(_ systemName: String) -> some View {
        Image(systemName: systemName)
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(.white)
            .padding(3)
            .background(.black.opacity(0.45), in: RoundedRectangle(cornerRadius: 4, style: .continuous))
            .padding(3)
    }

    private func triageActionButton(
        title: String,
        systemImage: String,
        tint: Color,
        action: (() -> Void)? = nil
    ) -> some View {
        Button {
            if let action, (selectedCount ?? 0) > 0 {
                action()
            } else {
                feedback.trigger("Quick Triage: \(title)")
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(.quaternary.opacity(0.55), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// Simple wrapping layout for tag pills inside the inspector.
private struct TagFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > 0 && currentX + size.width > maxWidth {
                currentX = 0
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }

        return CGSize(width: maxWidth.isFinite ? maxWidth : currentX, height: currentY + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var currentX = bounds.minX
        var currentY = bounds.minY
        var rowHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX > bounds.minX && currentX + size.width > bounds.maxX {
                currentX = bounds.minX
                currentY += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: currentX, y: currentY), proposal: ProposedViewSize(size))
            currentX += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

#Preview {
    QuickTriageInspectorView()
        .frame(width: 280, height: 640)
        .environment(MockActionFeedback())
}
