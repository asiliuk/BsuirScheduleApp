import SwiftUI
import ComposableArchitecture

struct RootView: View {
    @Bindable var store: StoreOf<RootFeature>

    var body: some View {
        TabView(selection: $store.selection) {
            Tab(value: .pinned) {
                PinnedFeatureView(
                    store: store.scope(\.pinned, action: \.pinned)
                )
            }

            Tab(value: .groups) {
                GroupsFeatureView(
                    store: store.scope(\.groups, action: \.groups)
                )
            }

            Tab(value: .lecturers) {
                LecturersFeatureView(
                    store: store.scope(\.lecturers, action: \.lecturers)
                )
            }

            Tab(value: .settings) {
                SettingsFeatureView(
                    store: store.scope(\.settings, action: \.settings)
                )
            }
        }
        .onOpenURL { store.send(.handleDeeplink($0)) }
        .sheet(isPresented: $store.isPremiumClubShown) {
            PremiumClubView()
        }
    }
}
