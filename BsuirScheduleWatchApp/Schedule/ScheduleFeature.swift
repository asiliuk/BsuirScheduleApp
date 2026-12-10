import Foundation
import CryptoKit
import ComposableArchitecture
import ScheduleCore
import LoadableFeature
import BsuirApi
import BsuirCore

@Reducer
struct ScheduleFeature {
    @ObservableState
    struct State {
        var source: ScheduleSource
        var schedule: LoadingState<LoadedScheduleFeature.State> = .initial

        fileprivate let showMark: Bool
        fileprivate let initialDisplayType: ScheduleDisplayType?

        init(source: ScheduleSource, showMark: Bool, initialDisplayType: ScheduleDisplayType? = nil) {
            self.source = source
            self.showMark = showMark
            self.initialDisplayType = initialDisplayType
        }
    }

    enum Action {
        enum Delegate {
            case showPremiumClub
        }

        case schedule(LoadingActionOf<LoadedScheduleFeature>)
        case delegate(Delegate)
    }

    @Dependency(\.apiClient) var apiClient
    @Dependency(\.pinnedScheduleHashService) var pinnedScheduleHashService

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .schedule(.fetchFinished):
                return updateScheduleLastKnownHash(
                    source: state.source,
                    response: state.schedule.loaded?.response
                )
            case .schedule(.loaded(.delegate(let action))):
                switch action {
                case .showPremiumClub:
                    return .send(.delegate(.showPremiumClub))
                }
            case .schedule, .delegate:
                return .none
            }
        }
        .load(state: \.schedule, action: \.schedule) { state, refresh in
            try await LoadedScheduleFeature.State(
                source: state.source,
                response: apiClient.schedule(source: state.source, refresh: refresh),
                showMark: state.showMark,
                initialDisplayType: state.initialDisplayType,
            )
        } loaded: {
            LoadedScheduleFeature()
        }
    }
}

private extension ScheduleFeature {
    private func updateScheduleLastKnownHash(
        source: ScheduleSource,
        response: ScheduleRequestResponse?
    ) -> Effect<Action> {
        return .run { [pinnedScheduleHashService] _ in
            let hashStorage = pinnedScheduleHashService.lastKnownHash(source)
            guard let response else { return hashStorage.value = nil }

            let encoder = JSONEncoder()
            encoder.outputFormatting = .sortedKeys

            let responseData = try encoder.encode(response)
            let responseHash = SHA256.hash(data: responseData).description
            hashStorage.value = responseHash
        }
    }
}

// MARK: - Navigation

extension ScheduleFeature.State {
    mutating func reset() {
        schedule.modify(\.loaded) { $0.reset() }
    }

    mutating func switchDisplayType(_ displayType: ScheduleDisplayType) {
        schedule.modify(\.loaded) { $0.switchDisplayType(displayType) }
    }
}
