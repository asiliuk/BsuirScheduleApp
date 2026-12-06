import SwiftUI
import ComposableArchitecture
import BsuirCore

struct AboutView: View {
    let version: String

    var body: some View {
        List {
            Section {
                Text(verbatim: version)
            } header: {
                Text(.screenSettingsAboutVersionSectionHeader)
            }
        }
        .navigationTitle(.screenSettingsAboutNavigationTitle)
    }
}
