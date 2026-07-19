import SwiftUI

enum AppearanceMode: String, CaseIterable {
    case system
    case light
    case dark

    var colorScheme: ColorScheme? {
        switch self {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}

@main
struct PresentMemoApp: App {
    @StateObject private var deckVM = DeckViewModel()
    @StateObject private var coachMarkManager = CoachMarkManager()
    @AppStorage("appearance.mode") private var appearanceMode = AppearanceMode.system.rawValue

    init() {
        UserDefaults.standard.register(defaults: [
            "ai.enabled": true
        ])
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(deckVM)
                .environmentObject(coachMarkManager)
                .preferredColorScheme(AppearanceMode(rawValue: appearanceMode)?.colorScheme)
        }
    }
}
