import Foundation
import ComposableArchitecture
import BsuirCore

@Reducer
struct SettingsFeature {
    @ObservableState
    struct State {
        @SharedReader(.isPremiumUser) var isPremiumUser

        @ObservationStateIgnored
        @Dependency(\.appInfo.version.description) var appVersion

        var networkAndData = NetworkAndDataFeature.State()
    }

    enum Action {
        case networkAndData(NetworkAndDataFeature.Action)
    }

    var body: some Reducer<State, Action> {
        Scope(\.networkAndData, action: \.networkAndData) {
            NetworkAndDataFeature()
        }
    }
}
