import SwiftUI
import ComposableArchitecture
import ReachabilityFeature

struct NetworkAndDataFeatureView: View {
    @Bindable var store: StoreOf<NetworkAndDataFeature>

    var body: some View {
        List {
            Section {
                ReachabilityView(store: store.scope(\.reachability, action: \.reachability))
            } header: {
                Text(.screenSettingsNetworkAndDataReachabilitySectionHeader)
            }

            Section {
                Button(.screenSettingsNetworkAndDataDataSectionClearCacheButton) {
                    store.send(.clearCacheTapped)
                }

                Button(.screenSettingsNetworkAndDataDataSectionReloadWidgetsButton) {
                    store.send(.reloadWidgetsTapped)
                }
            } header: {
                Text(.screenSettingsNetworkAndDataDataSectionHeader)
            }
        }
        .alert($store.scope(\.alert, action: \.alert))
        .navigationTitle(.screenSettingsNetworkAndDataNavigationTitle)
    }
}
