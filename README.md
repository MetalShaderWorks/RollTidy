# RollTidy

A clean, native macOS SwiftUI utility for organizing photos and videos **exclusively in the Apple Photos library** (via PhotoKit).

> **Current Status — Stage 1, Step 1 (Static Mock UI Shell)**  
> The app currently launches into a static 3-pane macOS prototype with placeholder data. Interactive controls display `"Not implemented yet"` feedback while PhotoKit integration and organization workflows are built out incrementally.

## Requirements

- macOS 15.0+ (Sequoia)
- Xcode 16+ (built and verified with Xcode 27.2)

## Build & Run

Open `RollTidy.xcodeproj` in Xcode and run the **RollTidy** scheme, or build from the command line:

```bash
xcodebuild -project RollTidy.xcodeproj -scheme RollTidy -destination 'platform=macOS' build
```

## Project Structure

```text
RollTidy/
├── RollTidy.xcodeproj/
├── RollTidy/
│   ├── App/                   # App entry point and mock action feedback
│   ├── Core/
│   │   ├── Analysis/          # Similarity, blur/quality, event clustering, video inspection
│   │   ├── Models/            # Domain & mock workspace models
│   │   ├── PhotoKit/          # PHPhotoLibrary auth, live sync, fetchers, album/trash ops
│   │   └── Utilities/         # Shared formatters and helpers
│   ├── DesignSystem/          # Reusable SwiftUI components (MediaThumbnailCard, etc.)
│   ├── Features/
│   │   ├── Duplicates/        # Duplicate & similar photo/video cleanup
│   │   ├── LargeVideos/       # Large video & storage space finder
│   │   ├── Metadata/          # Untagged & missing dates + tag/keyword editor
│   │   ├── Onboarding/        # Photo Library authorization & empty states
│   │   ├── Organizer/         # Auto-Group by Event, Event Albums, Move to Album
│   │   ├── QualityReview/     # Low quality / blurred detection & review
│   │   ├── Settings/          # App preferences
│   │   ├── Triage/            # Unorganized, Review Queue, Screenshots, Bursts
│   │   └── Workspace/         # 3-pane macOS shell (Sidebar, Toolbar, Grid, Inspector)
│   └── Resources/             # Assets.xcassets and entitlements
├── RollTidyTests/
└── RollTidyUITests/
```

## Roadmap (Backlog)

1. **Triage Inbox & Unorganized Media** — Live sync with System Photo Library, Unorganized view, Review Queue, Unsorted Videos, Batch Organize
2. **Duplicate & Similar Photo/Video Cleanup** — Detection, side-by-side comparison, safe move to *Recently Deleted*
3. **Smart Event Grouping & Album Organization** — Auto-Group by Event, one-click Event Albums, Move to Album, rule-based organization
4. **Large Video & Storage Space Finder** — Sort/filter by size, duration, resolution, and codec
5. **Screenshots, Bursts & Clutter Triage** — Fast Keep / Trash / Archive triage
6. **Low Quality / Blurred Detection** — Surface out-of-focus or blurry shots
7. **Metadata, Tags & Missing Dates** — Repair missing dates/locations and edit tags/keywords
8. **3-Pane Workspace & Quick Triage Inspector** — Native macOS sidebar, grouped multi-select grid, and Quick Triage inspector
