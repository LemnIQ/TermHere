import SwiftUI

struct SetupRootView: View {
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var coordinator: AppCoordinator
    @State private var selection: SetupSection

    let onFinish: () -> Void

    init(
        preferences: PreferencesStore,
        coordinator: AppCoordinator,
        initialSection: SetupSection,
        onFinish: @escaping () -> Void
    ) {
        self.preferences = preferences
        self.coordinator = coordinator
        self.onFinish = onFinish
        _selection = State(initialValue: initialSection)
    }

    var body: some View {
        HStack(spacing: 0) {
            SetupSidebar(selection: $selection)
                .frame(width: 250)

            VStack(spacing: 0) {
                SetupHeader(section: selection)
                    .padding(.horizontal, 32)
                    .padding(.top, 30)
                    .padding(.bottom, 22)

                Divider()

                Group {
                    switch selection {
                    case .terminal:
                        TerminalPickerView(
                            preferences: preferences,
                            onContinue: { selection = .behavior }
                        )
                    case .behavior:
                        BehaviorView(
                            preferences: preferences,
                            coordinator: coordinator,
                            onContinue: { selection = .finder }
                        )
                    case .finder:
                        FinderSetupView(
                            isConfigured: preferences.setupComplete,
                            isConfigurationReady: preferences.isConfigurationReady,
                            onBack: { selection = .behavior },
                            onFinish: onFinish
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .id(selection)
            }
            .background(.regularMaterial)
        }
        .frame(minWidth: 780, minHeight: 540)
    }
}

private struct SetupHeader: View {
    let section: SetupSection

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 5) {
                Text(section.title)
                    .font(.system(size: 25, weight: .semibold, design: .rounded))
                Text(section.subtitle)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Label("On demand", systemImage: "bolt.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(.green.opacity(0.1), in: Capsule())
                .help("TermHere launches when clicked and quits after opening your terminal.")
        }
    }
}
