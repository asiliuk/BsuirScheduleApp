import SwiftUI
import ComposableArchitecture
import BsuirUI
import StoreKit
import BsuirCore

struct SettingsFeatureView: View {
    let store: StoreOf<SettingsFeature>

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        PremiumClubView()
                    } label: {
                        Label {
                            Text(.screenPremiumClubNavigationTitle)
                            if store.isPremiumUser {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundStyle(.indigo)
                            }
                        } icon: {
                            Image(systemName: "flame.fill")
                                .foregroundStyle(.premiumGradient)
                        }
                    }
                }

                Section {
                    NavigationLink {
                        NetworkAndDataFeatureView(
                            store: store.scope(\.networkAndData, action: \.networkAndData)
                        )
                    } label: {
                        Text(.screenSettingsNetworkAndDataNavigationTitle)
                    }

                    NavigationLink {
                        AboutView(version: store.appVersion)
                    } label: {
                        Text(.screenSettingsAboutNavigationTitle)
                    }
                }
            }
            .navigationTitle(.screenSettingsNavigationTitle)
        }
    }
}

struct PremiumClubView: View {
    var body: some View {
        SubscriptionStoreView(productIDs: BsuirProduct.SubscriptionID.allCases.map(\.rawValue))
    }
}

#Preview {
    @Shared(.isPremiumUser) var isPremium
    $isPremium.withLock { $0 = true }

    return SettingsFeatureView(
        store: Store(
            initialState: SettingsFeature.State(),
            reducer: { EmptyReducer() }
        )
    )
}
