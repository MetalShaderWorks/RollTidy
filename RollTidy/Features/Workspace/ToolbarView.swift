import SwiftUI

/// Static macOS workspace top bar for Stage 1 Step 1.
struct WorkspaceToolbarBar: View {
    @Environment(MockActionFeedback.self) private var feedback
    @State private var fallbackSearchText = ""
    var searchText: Binding<String>? = nil
    var isLiveSyncActive: Bool = false
    var authorizationState: PhotoAuthorizationState = .authorized
    var selectedFilter: MediaFilterOption = .all
    var onSelectFilter: ((MediaFilterOption) -> Void)? = nil
    var selectedViewMode: WorkspaceViewMode = .grid
    var onSelectViewMode: ((WorkspaceViewMode) -> Void)? = nil
    var selectedSort: MediaSortOption = .dateTaken
    var onSelectSort: ((MediaSortOption) -> Void)? = nil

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
                ForEach(WorkspaceViewMode.allCases) { mode in
                    Button {
                        if let onSelectViewMode {
                            onSelectViewMode(mode)
                        } else {
                            feedback.trigger("View: \(mode.title)")
                        }
                    } label: {
                        Image(systemName: mode.systemImage)
                            .font(.system(size: 12, weight: .medium))
                            .frame(width: 28, height: 22)
                            .foregroundStyle(mode == selectedViewMode ? .primary : .secondary)
                            .background(
                                mode == selectedViewMode ? Color.white.opacity(0.14) : Color.clear,
                                in: RoundedRectangle(cornerRadius: 5, style: .continuous)
                            )
                    }
                    .buttonStyle(.plain)
                    .help(mode.title)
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

            Menu(selectedSort.rawValue) {
                ForEach(MediaSortOption.allCases) { option in
                    Button {
                        if let onSelectSort {
                            onSelectSort(option)
                        } else {
                            feedback.trigger("Sort: \(option.rawValue)")
                        }
                    } label: {
                        if option == selectedSort {
                            Label(option.rawValue, systemImage: "checkmark")
                        } else {
                            Text(option.rawValue)
                        }
                    }
                }
            }
            .menuStyle(.borderedButton)
            .controlSize(.regular)
        }
    }

    private var effectiveSearchText: Binding<String> {
        searchText ?? $fallbackSearchText
    }

    private var rightActionsCluster: some View {
        HStack(spacing: 10) {
            searchField

            if AppFeatureFlags.showUnimplementedUI {
                batchOrganizeButton
            }
        }
    }

    private var batchOrganizeButton: some View {
        Button("Batch Organize") {
            feedback.trigger("Batch Organize")
        }
        .buttonStyle(.borderedProminent)
        .tint(.blue)
        .controlSize(.regular)
    }

    private var searchField: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            TextField("Search", text: effectiveSearchText)
                .textFieldStyle(.plain)
                .font(.callout)
                .frame(width: 140)
                .onSubmit {
                    if searchText == nil {
                        feedback.trigger("Search")
                    }
                }
            if !effectiveSearchText.wrappedValue.isEmpty {
                Button {
                    effectiveSearchText.wrappedValue = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 5)
        .background(Color.primary.opacity(0.05), in: RoundedRectangle(cornerRadius: 7, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .strokeBorder(.quaternary, lineWidth: 1)
        )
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
