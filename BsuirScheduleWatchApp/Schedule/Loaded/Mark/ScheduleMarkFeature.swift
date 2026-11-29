import Foundation
import ComposableArchitecture
import ScheduleCore
import BsuirUI
import Favorites
import BsuirCore
import BsuirApi

@Reducer
struct ScheduleMarkFeature {
    @ObservableState
    struct State {
        let source: ScheduleSource
        
        var isFavorite: Bool {
            switch source {
            case .group(let name):
                favoriteGroupNames.contains(name)
            case .lector(let employee):
                favoriteLecturerIDs.contains(employee.id)
            }
        }

        var isPinned: Bool {
            pinnedSchedule.source == source
        }

        @Presents var alert: AlertState<PinPremiumAlertAction>?

        @SharedReader(.pinnedSchedule) private var pinnedSchedule
        @SharedReader(.favoriteGroupNames) private var favoriteGroupNames
        @SharedReader(.favoriteLecturerIDs) private var favoriteLecturerIDs
        @SharedReader(.isPremiumUser) fileprivate var isPremiumUser

        init(source: ScheduleSource) {
            self.source = source
        }
    }

    enum Action {
        public enum DelegateAction {
            case showPremiumClub
        }

        case pinButtonTapped
        case unpinButtonTapped

        case favoriteButtonTapped
        case unfavoriteButtonTapped

        case delegate(DelegateAction)
        case alert(PresentationAction<PinPremiumAlertAction>)
    }

    @Dependency(\.scheduleMarkingService) var scheduleMarkingService

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .pinButtonTapped where !state.isPremiumUser:
                state.alert = .premiumLocked
                return .none

            case .pinButtonTapped:
                return .run { [source = state.source] _ in
                    await scheduleMarkingService.pin(source)
                }

            case .unpinButtonTapped:
                return .run { [source = state.source] _ in
                    await scheduleMarkingService.unpin(source)
                }

            case .favoriteButtonTapped:
                return .run { [source = state.source] _ in
                    await scheduleMarkingService.favorite(source)
                }

            case .unfavoriteButtonTapped:
                return .run { [source = state.source] _ in
                    await scheduleMarkingService.unfavorite(source)
                }

            case .alert(.presented(.learnAboutPremiumClubButtonTapped)):
                return .send(.delegate(.showPremiumClub))

            case .alert, .delegate:
                return .none
            }
        }
        .ifLet(\.alert, action: \.alert)
    }
}
