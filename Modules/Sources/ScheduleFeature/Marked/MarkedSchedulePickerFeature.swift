import Foundation
import ComposableArchitecture
import ScheduleCore
import BsuirCore
import BsuirUI
import Favorites

@Reducer
public struct MarkedSchedulePickerFeature {
    @ObservableState
    public struct State {
        enum Selection: Identifiable, Hashable, CaseIterable {
            var id: Self { self }
            case pinned
            case favorite
            case nothing

            init(isFavorite: Bool, isPinned: Bool) {
                if isPinned {
                    self = .pinned
                } else if isFavorite {
                    self = .favorite
                } else {
                    self = .nothing
                }
            }
        }

        let source: ScheduleSource
        var selection: Selection
        @Presents var alert: AlertState<PinPremiumAlertAction>?
        @SharedReader(.isPremiumUser) var isPremiumUser

        init(source: ScheduleSource) {
            self.source = source
            @Dependency(\.scheduleMarkingService) var scheduleMarkingService
            selection = Selection(
                isFavorite: scheduleMarkingService.isCurrentlyFavorite(source),
                isPinned: scheduleMarkingService.isCurrentlyPinned(source)
            )
        }
    }

    public enum Action: BindableAction {
        public enum DelegateAction {
            case showPremiumClub
        }

        case task

        case _setIsFavorite(Bool)
        case _setIsPinned(Bool)

        case delegate(DelegateAction)
        case binding(BindingAction<State>)
        case alert(PresentationAction<PinPremiumAlertAction>)
    }

    @Dependency(\.scheduleMarkingService) var scheduleMarkingService

    public var body: some ReducerOf<Self> {
        BindingReducer()
            .onChange(of: \.selection) { oldSelection, selection in
                Reduce { state, action in
                    updateSelection(state: &state, oldSelection: oldSelection, selection: selection)
                }
            }

        Reduce { state, action in
            switch action {
            case .task:
                return .merge(
                    observeIsPinned(source: state.source),
                    observeIsFavorite(source: state.source)
                )

            case ._setIsFavorite(let value):
                state.selection = State.Selection(
                    isFavorite: value,
                    isPinned: scheduleMarkingService.isCurrentlyPinned(state.source)
                )
                return .none

            case ._setIsPinned(let value):
                state.selection = State.Selection(
                    isFavorite: scheduleMarkingService.isCurrentlyFavorite(state.source),
                    isPinned: value
                )
                return .none

            case .alert(.presented(.learnAboutPremiumClubButtonTapped)):
                return .send(.delegate(.showPremiumClub))

            case .binding, .alert, .delegate:
                return .none
            }
        }
        .ifLet(\.alert, action: \.alert)
    }

    private func observeIsPinned(source: ScheduleSource) -> Effect<Action> {
        .run { send in
            for await value in scheduleMarkingService.isPinned(source).values {
                await send(._setIsPinned(value))
            }
        }
    }

    private func observeIsFavorite(source: ScheduleSource) -> Effect<Action> {
        .run { send in
            for await value in scheduleMarkingService.isFavorite(source).values {
                await send(._setIsFavorite(value))
            }
        }
    }

    private func updateSelection(
        state: inout State,
        oldSelection: State.Selection,
        selection: State.Selection
    ) -> Effect<Action> {
        let source = state.source
        switch selection {
        case .favorite:
            return .run { _ in await scheduleMarkingService.favorite(source) }
        case .pinned:
            if state.isPremiumUser {
                return .run { _ in
                    await scheduleMarkingService.pin(source)
                }
            } else {
                state.alert = .premiumLocked
                state.selection = oldSelection
                return .none
            }
        case .nothing:
            return .run { _ in
                await scheduleMarkingService.unfavorite(source)
                await scheduleMarkingService.unpin(source)
            }
        }
    }
}
