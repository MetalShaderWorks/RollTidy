import SwiftUI

/// Static bottom status bar for Stage 1 Step 1.
struct StatusFooterView: View {
    @Environment(MockActionFeedback.self) private var feedback

    var body: some View {
        VStack(spacing: 0) {
            Divider()

            HStack(spacing: 12) {
                Text(MockWorkspaceData.statusBarLeft)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Spacer()

                Text(MockWorkspaceData.statusBarRight)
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
}

#Preview {
    StatusFooterView()
        .environment(MockActionFeedback())
        .frame(width: 1120)
}
