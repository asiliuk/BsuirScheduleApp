import Foundation
import ComposableArchitecture
import BsuirCore

@Reducer
struct RootFeature {
    @ObservableState
    struct State {
        var pinned = PinnedFeature.State()
        var groups = GroupsFeature.State()
        var lecturers = LecturersFeature.State()
        var settings = SettingsFeature.State()
        var freeLove = FreeLoveFeature.State()
    }

    enum Action {
        case appBecameActive

        case pinned(PinnedFeature.Action)
        case groups(GroupsFeature.Action)
        case lecturers(LecturersFeature.Action)
        case settings(SettingsFeature.Action)
        case freeLove(FreeLoveFeature.Action)
    }

    @Dependency(\.productsService) var productsService

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .appBecameActive:
                return .run { _ in await productsService.refresh() }
            case .pinned, .groups, .lecturers, .settings, .freeLove:
                return .none
            }
        }

        Scope(\.pinned, action: \.pinned) {
            PinnedFeature()
        }

        Scope(\.groups, action: \.groups) {
            GroupsFeature()
        }

        Scope(\.lecturers, action: \.lecturers) {
            LecturersFeature()
        }

        Scope(\.settings, action: \.settings) {
            SettingsFeature()
        }

        Scope(\.freeLove, action: \.freeLove) {
            FreeLoveFeature()
        }
    }
}
