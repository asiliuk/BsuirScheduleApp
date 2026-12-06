import Foundation
import ComposableArchitecture
import ReachabilityFeature
import BsuirApi
import BsuirCore
import BsuirUI
import Kingfisher

@Reducer
struct NetworkAndDataFeature {
    @ObservableState
    struct State {
        @Presents var alert: AlertState<Action.AlertAction>?

        var reachability = ReachabilityFeature.State(host: "iis.bsuir.by")
    }

    enum Action {
        public typealias AlertAction = Never

        case clearCacheTapped
        case reloadWidgetsTapped

        case reachability(ReachabilityFeature.Action)
        case alert(PresentationAction<AlertAction>)
    }

    @Dependency(\.apiClient.clearCache) var clearNetworkCache
    @Dependency(\.imageCache) var imageCache
    @Dependency(\.widgetService) var widgetService

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .clearCacheTapped:
                state.alert = .clearCache
                return .run { _ in
                    await clearNetworkCache()
                    await imageCache.clearCache()
                }

            case .reloadWidgetsTapped:
                state.alert = .reloadWidgets
                return .run { _ in
                    await clearNetworkCache()
                    await imageCache.clearCache()
                    await widgetService.reloadAll()
                }

            case .reachability, .alert:
                return .none
            }
        }
        .ifLet(\.$alert, action: \.alert)

        Scope(\.reachability, action: \.reachability) {
            ReachabilityFeature()
        }
    }
}
