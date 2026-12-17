import Foundation

/// Display layout modes controlled by the toolbar view-switcher buttons.
enum WorkspaceViewMode: String, CaseIterable, Identifiable, Sendable {
    case grid
    case details
    case sideBySide
    case groupedByDate

    var id: String { rawValue }

    var title: String {
        switch self {
        case .grid:
            return "Grid"
        case .details:
            return "Details"
        case .sideBySide:
            return "Side-by-Side"
        case .groupedByDate:
            return "Grouped by Date"
        }
    }

    var systemImage: String {
        switch self {
        case .grid:
            return "square.grid.2x2"
        case .details:
            return "slider.horizontal.3"
        case .sideBySide:
            return "rectangle.split.2x1"
        case .groupedByDate:
            return "calendar"
        }
    }
}
