import SwiftUI

struct SidebarView: View {
    @Environment(MockActionFeedback.self) private var feedback

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerRow

                sidebarSection(
                    title: "TRIAGE INBOX",
                    items: MockWorkspaceData.triageInboxItems
                )

                sidebarSection(
                    title: "SMART SUGGESTIONS",
                    items: MockWorkspaceData.smartSuggestionItems
                )

                VStack(alignment: .leading, spacing: 4) {
                    sidebarSection(
                        title: "APPLE PHOTOS ALBUMS",
                        items: MockWorkspaceData.applePhotosAlbums
                    )

                    Button {
                        feedback.trigger("New Album")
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

            Text("ROLLTIDY")
                .font(.system(size: 13, weight: .bold, design: .default))
                .tracking(0.8)
                .foregroundStyle(.primary)

            Spacer()
        }
        .padding(.horizontal, 8)
        .padding(.bottom, 2)
    }

    private func sidebarSection(title: String, items: [MockWorkspaceData.SidebarItem]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.4)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.bottom, 3)

            ForEach(items) { item in
                sidebarRow(item)
            }
        }
    }

    private func sidebarRow(_ item: MockWorkspaceData.SidebarItem) -> some View {
        Button {
            feedback.trigger(item.title)
        } label: {
            HStack(spacing: 8) {
                Image(systemName: item.systemImage)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(item.isSelected ? .white : .accentColor)
                    .frame(width: 18, alignment: .center)

                Text(item.title)
                    .font(.system(size: 13, weight: item.isSelected ? .medium : .regular))
                    .foregroundStyle(item.isSelected ? .white : .primary)
                    .lineLimit(1)

                Spacer(minLength: 6)

                if let count = item.count {
                    Text(count.formatted(.number))
                        .font(.system(size: 11, weight: .medium).monospacedDigit())
                        .foregroundStyle(item.isSelected ? .white : .secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(item.isSelected ? Color.white.opacity(0.22) : Color.primary.opacity(0.07))
                        )
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background {
                if item.isSelected {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Color.accentColor)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SidebarView()
        .environment(MockActionFeedback())
        .frame(height: 640)
}
