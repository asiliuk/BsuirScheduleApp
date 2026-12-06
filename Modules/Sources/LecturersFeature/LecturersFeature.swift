import Foundation
import ComposableArchitecture
import EntityScheduleFeature
import LoadableFeature
import ScheduleFeature
import ScheduleCore
import BsuirApi

@Reducer
public struct LecturersFeature {
    @ObservableState
    public struct State {
        /// Designed to defer lector schedule presentation to the moment when lectors list was loaded
        enum LectorPresentationMode: Equatable {
            /// initial state, attempts to present lector in this mode would end up deferred
            case initial
            /// deferred, means that there were attempt to present lector before data was loaded
            case deferred(id: Int, displayType: ScheduleDisplayType)
            /// immediate, meaning component was presented and all attempts to present lector should not be deferred
            case immediate
        }

        // MARK: Navigation
        var selectedLector: LectorScheduleFeature.State?
        var path = StackState<EntityScheduleFeatureV2.State>()
        var lectorPresentationMode: LectorPresentationMode = .initial

        // MARK: Placeholder
        var hasPinnedPlaceholder: Bool { pinnedSchedule.source?.is(\.lector) ?? false }
        var favoritesPlaceholderCount: Int { favoriteLecturerIDs.count }

        // MARK: Lecturers
        var lecturers: LoadingState<LoadedLecturersFeature.State> = .initial
        @SharedReader(.favoriteLecturerIDs) var favoriteLecturerIDs
        @SharedReader(.pinnedSchedule) var pinnedSchedule

        public init() {}
    }

    public enum Action {
        public enum Delegate {
            case showPremiumClubPinned
        }

        case selectedLector(LectorScheduleFeature.Action)
        case path(StackAction<EntityScheduleFeatureV2.State, EntityScheduleFeatureV2.Action>)
        case lecturers(LoadingActionOf<LoadedLecturersFeature>)

        case delegate(Delegate)
    }

    @Dependency(\.apiClient) var apiClient

    public init() {}

    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .lecturers(.fetchFinished):
                state.presentDeferredLectorIfNeeded()
                return .none

            case .lecturers(.loaded(.lecturerRows(.element(_, action: .mark(.delegate(let action)))))):
                switch action {
                case .showPremiumClub:
                    return .send(.delegate(.showPremiumClubPinned))
                }

            case .path(.element(_, .group(.schedule(.delegate(let action))))),
                 .path(.element(_, .lector(.schedule(.delegate(let action))))),
                 .selectedLector(.schedule(.delegate(let action))):
                switch action {
                case .showPremiumClubPinned:
                    return .send(.delegate(.showPremiumClubPinned))
                case .showLectorSchedule(let employee):
                    state.path.append(.lector(.init(lector: employee)))
                    return .none
                case .showGroupSchedule(let groupName):
                    state.path.append(.group(.init(groupName: groupName)))
                    return .none
                }

            case .delegate, .selectedLector, .path, .lecturers:
                return .none
            }
        }
        .load(state: \.lecturers, action: \.lecturers) { _, isRefresh in
            let lecturers = try await apiClient.lecturers(isRefresh)
            return LoadedLecturersFeature.State(lecturers: lecturers)
        } loaded: {
            LoadedLecturersFeature()
        }
        .forEach(\.path, action: \.path)
        .ifLet(\.selectedLector, action: \.selectedLector) {
            LectorScheduleFeature()
        }
        .onChange(of: \.lecturers.loaded?.selectedLector) { _, selectedLector in
            Reduce { state, _ in
                if state.selectedLector?.lector != selectedLector {
                    state.selectedLector = selectedLector.map { LectorScheduleFeature.State(lector: $0) }
                }
                return .none
            }
        }
    }
}
