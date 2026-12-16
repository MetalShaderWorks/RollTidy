import SwiftUI

/// Stage 1 Step 1 static 3-pane workspace matching the RollTidy mock UI.
struct WorkspaceView: View {
    var body: some View {
        VStack(spacing: 0) {
            WorkspaceToolbarBar()

            Divider()

            HStack(spacing: 0) {
                SidebarView()
                    .frame(width: 240)

                Divider()

                MediaGridView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()

                QuickTriageInspectorView()
                    .frame(width: 290)
            }

            StatusFooterView()
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .notImplementedBanner()
    }
}

#Preview {
    WorkspaceView()
        .environment(MockActionFeedback())
        .frame(width: 1360, height: 840)
}
