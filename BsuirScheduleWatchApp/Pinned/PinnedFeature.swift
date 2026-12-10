import Foundation
import ComposableArchitecture
import BsuirCore
import ScheduleCore
public import Combine

@Reducer
struct PinnedFeature {
    @ObservableState
    struct State {
        @SharedReader(.isPremiumUser) var isPremiumUser
        var schedule: ScheduleFeature.State?

        init() {
            @Dependency(\.pinnedScheduleService.currentSchedule) var pinnedSchedule
            schedule = pinnedSchedule().map { ScheduleFeature.State(source: $0, showMark: false) }
        }
    }

    enum Action {
        enum Delegate {
            case showPremiumClub
        }

        case task
        case onLearnMoreTapped
        case setPinnedSchedule(ScheduleSource?)
        case schedule(ScheduleFeature.Action)
        case delegate(Delegate)
    }

    @Dependency(\.pinnedScheduleService.schedule) var pinnedSchedule

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .task:
                return .run { [pinnedSchedule] send in
                    for await source in pinnedSchedule().removeDuplicates().values {
                        await send(.setPinnedSchedule(source))
                    }
                }
            case .setPinnedSchedule(let source):
                if state.schedule?.source != source {
                    state.schedule = source.map { ScheduleFeature.State(source: $0, showMark: false) }
                }
                return .none
            case .onLearnMoreTapped:
                return .send(.delegate(.showPremiumClub))
            case .schedule, .delegate:
                return .none
            }
        }
        .ifLet(\.schedule, action: \.schedule) {
            ScheduleFeature()
        }
    }
}

// MARK: - Navigation

extension PinnedFeature.State {
    mutating func open(source: ScheduleSource) {
        schedule = ScheduleFeature.State(source: source, showMark: false)
    }

    mutating func reset() {
        schedule?.reset()
    }

    mutating func switchDisplayType(_ displayType: ScheduleDisplayType) {
        schedule?.switchDisplayType(displayType)
    }
}
