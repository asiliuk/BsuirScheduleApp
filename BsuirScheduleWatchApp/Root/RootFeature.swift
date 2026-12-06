import Foundation
import ComposableArchitecture
import BsuirCore
import Favorites
import ScheduleCore

@Reducer
struct RootFeature {
    enum Selection: Hashable {
        case pinned
        case groups
        case lecturers
        case settings
    }

    @ObservableState
    struct State {
        var selection: Selection = .pinned
        var pinned = PinnedFeature.State()
        var groups = GroupsFeature.State()
        var lecturers = LecturersFeature.State()
        var settings = SettingsFeature.State()

        init() {
            handleInitialSelection()
        }
    }

    enum Action {
        case appBecameActive
        case setSelection(Selection)

        case pinned(PinnedFeature.Action)
        case groups(GroupsFeature.Action)
        case lecturers(LecturersFeature.Action)
        case settings(SettingsFeature.Action)
    }

    @Dependency(\.productsService) var productsService

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .appBecameActive:
                return .run { _ in await productsService.refresh() }
            case .setSelection(let selection):
                state.selection = selection
                return .none
            case .pinned, .groups, .lecturers, .settings:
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
    }
}

// MARK: - Selection

private extension RootFeature.State {
    mutating func handleInitialSelection() {
        @SharedReader(.isPremiumUser) var isPremiumUser
        @Dependency(\.pinnedScheduleService) var pinnedScheduleService
        @Dependency(\.favorites) var favorites

        let initialScreen = InitialScreen.initial(
            isPremiumUser: isPremiumUser,
            pinned: pinnedScheduleService.currentSchedule(),
            favoriteGroups: favorites.currentGroupNames,
            favoriteLecturers: favorites.currentLectorIds
        )

        switch initialScreen {
        case .pinned(let source):
            selection = .pinned
            pinned.open(source: source)
        case .group(let name):
            selection = .groups
            if let name {
                groups.openGroup(name: name)
            } else {
                groups.reset()
            }
        case .lecturer(let id):
            selection = .lecturers
            if let id {
                lecturers.openLecturer(id: id)
            } else {
                lecturers.reset()
            }
        }
    }
}
