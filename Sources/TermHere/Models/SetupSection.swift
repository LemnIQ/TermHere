enum SetupSection: String, CaseIterable, Identifiable {
    case terminal
    case behavior
    case finder

    var id: Self { self }

    var title: String {
        switch self {
        case .terminal:
            "Terminal"
        case .behavior:
            "Behavior"
        case .finder:
            "Finder button"
        }
    }

    var subtitle: String {
        switch self {
        case .terminal:
            "Choose where folders open"
        case .behavior:
            "Test the one-click action"
        case .finder:
            "Add TermHere to the toolbar"
        }
    }

    var symbolName: String {
        switch self {
        case .terminal:
            "apple.terminal"
        case .behavior:
            "slider.horizontal.3"
        case .finder:
            "folder.badge.gearshape"
        }
    }
}
