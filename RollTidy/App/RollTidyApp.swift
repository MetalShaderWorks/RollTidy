import SwiftUI

@main
struct RollTidyApp: App {
    @State private var feedback = MockActionFeedback()

    var body: some Scene {
        WindowGroup {
            WorkspaceView()
                .frame(minWidth: 1200, minHeight: 760)
                .environment(feedback)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1360, height: 840)
    }
}
