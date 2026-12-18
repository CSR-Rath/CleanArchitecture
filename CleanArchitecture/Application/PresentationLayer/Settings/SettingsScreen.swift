import SwiftUI

struct SettingsScreen: View {
    @AppStorage("appearance.darkMode") private var isDarkModeEnabled = false

    var body: some View {
        Form {
            Section("Appearance") {
                Toggle("Dark mode", isOn: $isDarkModeEnabled)
                    .accessibilityIdentifier("settings_dark_mode_toggle")
            }
        }
        .navigationTitle("Settings")
    }
}
