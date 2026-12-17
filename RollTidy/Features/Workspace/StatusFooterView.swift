import SwiftUI

/// Static bottom status bar for Stage 1 Step 1.
struct StatusFooterView: View {
    @Environment(MockActionFeedback.self) private var feedback
    var isLiveSyncActive: Bool = false
    var unorganizedCount: Int? = nil

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 12) {
                Text(leftStatusText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer()

                Text(rightStatusText)
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(.bar)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            feedback.trigger("Status Bar")
        }
    }

    private var leftStatusText: String {
        if isLiveSyncActive {
            return "Connected directly to Apple Photos Library • All changes sync in-place"
        }
        return "Waiting for Apple Photos Library access"
    }

    private var rightStatusText: String {
        if let unorganizedCount {
            return "\(unorganizedCount.formatted(.number)) unorganized items"
        }
        return MockWorkspaceData.statusBarRight
    }
}

#Preview {
    StatusFooterView()
        .environment(MockActionFeedback())
        .frame(width: 1120)
}
