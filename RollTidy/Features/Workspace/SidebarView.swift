import SwiftUI

struct SidebarView: View {
    @Environment(MockActionFeedback.self) private var feedback
    var unorganizedCount: Int? = nil
    var selectedSection: TriageInboxSection = .unorganized
    var reviewQueueCount: Int? = nil
    var onSelectSection: ((TriageInboxSection) -> Void)? = nil
    var albums: [PhotoAlbumItem]? = nil
    var selectedDestination: SidebarDestination? = nil
    var onSelectDestination: ((SidebarDestination) -> Void)? = nil
    var onNewAlbum: (() -> Void)? = nil

    private var effectiveDestination: SidebarDestination {
        selectedDestination ?? .inbox(selectedSection)
    }

    private var visibleTriageInboxItems: [MockWorkspaceData.SidebarItem] {
        if AppFeatureFlags.showUnimplementedUI {
            return MockWorkspaceData.triageInboxItems
        }
        return MockWorkspaceData.triageInboxItems.filter {
            $0.id == "unorganized" || $0.id == "review"
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerRow

                sidebarSection(
                    title: "TRIAGE INBOX",
                    items: visibleTriageInboxItems
                )

                if AppFeatureFlags.showUnimplementedUI {
                    sidebarSection(
                        title: "SMART SUGGESTIONS",
                        items: MockWorkspaceData.smartSuggestionItems
                    )
                }

                VStack(alignment: .leading, spacing: 4) {
                    if let albums {
                        liveAlbumsSection(albums)
                    } else {
                        sidebarSection(
                            title: "APPLE PHOTOS ALBUMS",
                            items: MockWorkspaceData.applePhotosAlbums
                        )
                    }

                    Button {
                        if let onNewAlbum {
                            onNewAlbum()
                        } else {
                            feedback.trigger("New Album")
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 12, weight: .semibold))
                                .frame(width: 18, alignment: .center)
                            Text("New Album...")
                                .font(.system(size: 13))
                            Spacer()
                        }
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 14)
        }
        .frame(minWidth: 220, idealWidth: 240, maxWidth: 280)
        .background(.background.secondary)
    }

    private var headerRow: some View {
        HStack(spacing: 10) {
            if let appIcon = NSApp?.applicationIconImage {
                Image(nsImage: appIcon)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 26, height: 26)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(white: 0.24), Color(white: 0.12)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 26, height: 26)
                        .overlay(
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .strokeBorder(.white.opacity(0.14), lineWidth: 0.5)
                        )

                    Image(systemName: "photo.badge.checkmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }

            Text("ROLLTIDY")
                .font(.system(size: 13, weight: .bold, design: .default))
                .tracking(0.8)
                .foregroundStyle(.primary)

            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 2)
    }

    private func liveAlbumsSection(_ albums: [PhotoAlbumItem]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            sectionHeader("APPLE PHOTOS ALBUMS")

            ForEach(albums) { album in
                sidebarRowView(
                    title: album.title,
                    systemImage: album.systemImage,
                    count: album.assetCount > 0 ? album.assetCount : nil,
                    selected: effectiveDestination == .album(album.id)
                ) {
                    if let onSelectDestination {
                        onSelectDestination(.album(album.id))
                    } else {
                        feedback.trigger(album.title)
                    }
                }
            }
        }
    }

    private func sidebarSection(title: String, items: [MockWorkspaceData.SidebarItem]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            sectionHeader(title)

            ForEach(items) { item in
                sidebarRow(item)
            }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .tracking(0.4)
            .foregroundStyle(.secondary)
            .padding(.horizontal, 10)
            .padding(.bottom, 3)
    }

    private func sidebarRow(_ item: MockWorkspaceData.SidebarItem) -> some View {
        sidebarRowView(
            title: item.title,
            systemImage: item.systemImage,
            count: displayedCount(for: item),
            selected: isSelected(item)
        ) {
            handleRowTap(item)
        }
    }

    private func sidebarRowView(
        title: String,
        systemImage: String,
        count: Int?,
        selected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(selected ? .white : .accentColor)
                    .frame(width: 18, alignment: .center)

                Text(title)
                    .font(.system(size: 13, weight: selected ? .medium : .regular))
                    .foregroundStyle(selected ? .white : .primary)
                    .lineLimit(1)

                Spacer(minLength: 6)

                if let count {
                    Text(count.formatted(.number))
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(selected ? .white : .secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(selected ? Color.white.opacity(0.22) : Color.primary.opacity(0.07))
                        )
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                if selected {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func handleRowTap(_ item: MockWorkspaceData.SidebarItem) {
        switch item.id {
        case "unorganized":
            if let onSelectDestination {
                onSelectDestination(.inbox(.unorganized))
            } else if let onSelectSection {
                onSelectSection(.unorganized)
            } else {
                feedback.trigger(item.title)
            }
        case "review":
            if let onSelectDestination {
                onSelectDestination(.inbox(.reviewQueue))
            } else if let onSelectSection {
                onSelectSection(.reviewQueue)
            } else {
                feedback.trigger(item.title)
            }
        default:
            feedback.trigger(item.title)
        }
    }

    private func isSelected(_ item: MockWorkspaceData.SidebarItem) -> Bool {
        switch item.id {
        case "unorganized":
            return effectiveDestination == .inbox(.unorganized)
        case "review":
            return effectiveDestination == .inbox(.reviewQueue)
        default:
            return item.isSelected
        }
    }

    private func displayedCount(for item: MockWorkspaceData.SidebarItem) -> Int? {
        if item.id == "unorganized" {
            return unorganizedCount ?? item.count
        }
        if item.id == "review" {
            return reviewQueueCount ?? item.count
        }
        return item.count
    }
}

#Preview {
    SidebarView()
        .environment(MockActionFeedback())
        .frame(height: 640)
}
