import Foundation
import ScheduleCore
import ComposableArchitecture
import BsuirUI

@Reducer
struct LoadedScheduleFeature {
    @ObservableState
    struct State {
        var title: String {
            guard let subgroup = viewOptions.subgroup?.selected else { return source.title }
            return "\(source.title)/\(subgroup)"
        }

        let source: ScheduleSource
        let response: ScheduleRequestResponse
        var viewOptions: ScheduleViewOptionsFeature.State
        var mark: ScheduleMarkFeature.State?

        var continuous: ContinuousScheduleFeature.State
        var day: DayScheduleFeature.State
        var exams: ExamsScheduleFeature.State

        @Shared var sharedNow: Date

        init(
            source: ScheduleSource,
            response: ScheduleRequestResponse,
            showMark: Bool,
            initialDisplayType: ScheduleDisplayType?
        ) {
            self.source = source
            self.response = response

            @Dependency(\.date.now) var now
            self._sharedNow = Shared(value: now)

            let continuous = ContinuousScheduleFeature.State(
                schedule: response.schedule,
                startDate: response.startDate,
                endDate: response.endDate,
                sharedNow: _sharedNow
            )
            self.continuous = continuous

            self.day = DayScheduleFeature.State(
                daySchedule: response.schedule,
                startDate: response.startDate,
                endDate: response.endDate,
                sharedNow: _sharedNow
            )

            let exams = ExamsScheduleFeature.State(
                exams: response.exams,
                startDate: response.startExamsDate,
                endDate: response.endExamsDate,
                sharedNow: _sharedNow
            )
            self.exams = exams

            let displayType: ScheduleDisplayType = if let initialDisplayType {
                initialDisplayType
            } else if continuous.days.isEmpty, !exams.days.isEmpty {
                .exams
            } else {
                .continuous
            }

            self.viewOptions = ScheduleViewOptionsFeature.State(
                source: source,
                displayType: displayType,
                maxSubgroup: response.maxSubgroup
            )

            if showMark {
                mark = ScheduleMarkFeature.State(source: source)
            }
        }
    }

    enum Action {
        enum Delegate {
            case showPremiumClub
        }

        case onAppear
        case continuous(ContinuousScheduleFeature.Action)
        case day(DayScheduleFeature.Action)
        case exams(ExamsScheduleFeature.Action)
        case viewOptions(ScheduleViewOptionsFeature.Action)
        case mark(ScheduleMarkFeature.Action)

        case delegate(Delegate)
    }

    @Dependency(\.date.now) var now

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .onAppear:
                state.$sharedNow.withLock { $0 = now }
                state.updateRelevantPair()
                return .none
            case .exams(.delegate(let action)):
                switch action {
                case .switchToSchedule:
                    state.viewOptions.displayType = .compact
                    return .none
                }
            case .mark(.delegate(let action)):
                switch action {
                case .showPremiumClub:
                    return .send(.delegate(.showPremiumClub))
                }
            case .continuous, .day, .exams, .viewOptions, .mark, .delegate:
                return .none
            }
        }
        .ifLet(\.mark, action: \.mark) {
            ScheduleMarkFeature()
        }

        Scope(\.viewOptions, action: \.viewOptions) {
            ScheduleViewOptionsFeature()
        }

        Scope(\.continuous, action: \.continuous) {
            ContinuousScheduleFeature()
        }

        Scope(\.day, action: \.day) {
            DayScheduleFeature()
        }

        Scope(\.exams, action: \.exams) {
            ExamsScheduleFeature()
        }
    }
}

// MARK: - Navigation

extension LoadedScheduleFeature.State {
    mutating func reset() {
        updateRelevantPair()
    }

    mutating func switchDisplayType(_ displayType: ScheduleDisplayType) {
        viewOptions.displayType = displayType
    }
}

// MARK: - Relevant Pair

extension LoadedScheduleFeature.State {
    mutating func updateRelevantPair() {
        let filteringMode = (viewOptions.subgroup?.selected).map(PairFilteringMode.keepingSubgroup) ?? .noFiltering
        let relevantContinuousPair = continuous.days.lazy
            .flatMap { $0.pairs }
            .filter { !$0.isFiltered(by: filteringMode) }
            .first { $0.progress.value < 1 }
        continuous.relevantPairScrollRequest = relevantContinuousPair.map { ScrollRequest(id: $0.id) }
    }
}
