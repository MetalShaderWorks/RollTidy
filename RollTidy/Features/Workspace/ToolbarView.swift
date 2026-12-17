import SwiftUI

/// Static macOS workspace top bar for Stage 1 Step 1.
struct WorkspaceToolbarBar: View {
    @Environment(MockActionFeedback.self) private var feedback
    @State private var searchText = ""
    var isLiveSyncActive: Bool = false
    var authorizationState: PhotoAuthorizationState = .authorized
    var selectedFilter: MediaFilterOption = .all
    var onSelectFilter: ((MediaFilterOption) -> Void)? = nil

    private let viewModes: [(name: String, systemImage: String, isSelected: Bool)] = [
        ("Grid View", "square.grid.2x2", true),
        ("List View", "slider.horizontal.3", false),
        ("Split View", "rectangle.split.2x1", false),
        ("Calendar View", "calendar", false)
    ]

    var body: some View {
        HStack(spacing: 16) {
            leftTitleCluster

            Spacer(minLength: 8)

            centerControlsCluster

            Spacer(minLength: 8)

            rightActionsCluster
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.bar)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    private var leftTitleCluster: some View {
        HStack(spacing: 12) {
            Text("RollTidy")
                .font(.headline.weight(.semibold))

            VStack(alignment: .leading, spacing: 1) {
                Text("System Photo Library")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.primary)

                HStack(spacing: 5) {
                    Circle()
                        .fill(syncStatusColor)
                        .frame(width: 6, height: 6)
                    Text(syncStatusText)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            )
        }
    }

    private var centerControlsCluster: some View {
        HStack(spacing: 10) {
            HStack(spacing: 2) {
                ForEach(viewModes, id: \.systemImage) { mode in
                    Button {
                        feedback.trigger(mode.name)
                    } label: {
                        Image(systemName: mode.systemImage)
                            .font(.system(size: 12, weight: .medium))
                            .frame(width: 28, height: 22)
                            .foregroundStyle(mode.isSelected ? .primary : .secondary)
                            .background(
                                mode.isSelected ? Color.primary.opacity(0.10) : Color.clear,
                                in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(mode.name)
                }
            }
            .padding(2)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            )

            Menu(selectedFilter.rawValue) {
                ForEach(MediaFilterOption.allCases) { option in
                    Button {
                        if let onSelectFilter {
                            onSelectFilter(option)
                        } else {
                            feedback.trigger("Filter: \(option.rawValue)")
                        }
                    } label: {
                        if option == selectedFilter {
                            Label(option.rawValue, systemImage: "checkmark")
                        } else {
                            Text(option.rawValue)
                        }
                    }
                }
            }
            .menuStyle(.borderedButton)
            .controlSize(.regular)

            Menu("Date Taken") {
                ForEach(MockWorkspaceData.sortOptions, id: \.self) { option in
                    Button(option) {
                        feedback.trigger("Sort: \(option)")
                    }
                }
            }
            .menuStyle(.borderedButton)
            .controlSize(.regular)
        }
    }

    private var rightActionsCluster: some View {
        HStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                TextField("Search", text: $searchText)
                    .textFieldStyle(.plain)
                    .font(.callout)
                    .frame(width: 140)
                    .onSubmit {
                        feedback.trigger("Search")
                    }
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(.quaternary, lineWidth: 1)
            )

            Button("Batch Organize") {
                feedback.trigger("Batch Organize")
            }
            .buttonStyle(.borderedProminent)
            .tint(.blue)
            .controlSize(.regular)
        }
    }

    private var syncStatusColor: Color {
        if isLiveSyncActive {
            return .green
        }
        return authorizationState.isAuthorized ? .gray : .orange
    }

    private var syncStatusText: String {
        if isLiveSyncActive {
            return "Linked to Apple Photos • Live Sync"
        }
        return authorizationState.isAuthorized
            ? "Apple Photos • Ready"
            : "Apple Photos • Access Required"
    }
}

#Preview {
    WorkspaceToolbarBar()
        .environment(MockActionFeedback())
        .frame(width: 1120)
}
