import SwiftUI

@main
struct RollTidyApp: App {
    @State private var feedback = MockActionFeedback()
    @State private var photoLibrary = PhotoLibraryService(reviewQueueStore: SQLiteReviewQueueStore())
    @State private var thumbnailCache = ThumbnailCache()

    var body: some Scene {
        WindowGroup {
            WorkspaceView()
                .frame(minWidth: 1200, minHeight: 760)
                .environment(feedback)
                .environment(photoLibrary)
                .environment(thumbnailCache)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1360, height: 840)

        WindowGroup(for: PhotoAssetItem.self) { $item in
            if let item {
                MediaViewerWindow(item: item)
                    .frame(minWidth: 640, minHeight: 480)
            }
        }
        .defaultSize(width: 960, height: 700)
    }
}
