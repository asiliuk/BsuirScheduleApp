import Foundation
import ComposableArchitecture
import BsuirCore
import Favorites
import ScheduleCore
import Deeplinking
import URLRouting
import BsuirApi

@Reducer
struct RootFeature {
    nonisolated enum Selection: Hashable {
        case pinned
        case groups
        case lecturers
        case settings
    }

    @ObservableState
    struct State {
        var selection: Selection = .pinned
        var isPremiumClubShown = false

        var pinned = PinnedFeature.State()
        var groups = GroupsFeature.State()
        var lecturers = LecturersFeature.State()
        var settings = SettingsFeature.State()

        init() {
            handleInitialSelection()
        }
    }

    enum Action: BindableAction {
        case appBecameActive
        case handleDeeplink(URL)

        case pinned(PinnedFeature.Action)
        case groups(GroupsFeature.Action)
        case lecturers(LecturersFeature.Action)
        case settings(SettingsFeature.Action)

        case binding(BindingAction<State>)
    }

    @Dependency(\.productsService) var productsService

    var body: some Reducer<State, Action> {
        BindingReducer()

        Reduce { state, action in
            switch action {
            case .appBecameActive:
                return .run { _ in await productsService.refresh() }
            case .handleDeeplink(let url):
                do {
                    let deeplink = try deeplinkRouter.match(url: url)
                    state.handleDeeplink(deeplink)
                } catch {
                    assertionFailure("Failed to parse deeplink. \(error.localizedDescription)")
                }
                return .none

            case .pinned(.schedule(.delegate(.showPremiumClub))),
                .groups(.path(.element(_, .delegate(.showPremiumClub)))),
                .lecturers(.path(.element(_, .delegate(.showPremiumClub)))),
                .pinned(.delegate(.showPremiumClub)):
                state.isPremiumClubShown = true
                return .none

            case .pinned, .groups, .lecturers, .settings, .binding:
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

    mutating func handleDeeplink(_ deeplink: Deeplink) {
        switch deeplink {
        case .pinned(let displayType),
            .group(pinned.schedule?.source.groupName, let displayType),
            .lector(pinned.schedule?.source.lector?.id, let displayType):
            selection = .pinned
            pinned.reset()
            if let displayType = displayType?.scheduleDisplayType {
                pinned.switchDisplayType(displayType)
            }
        case .groups:
            selection = .groups
            groups.reset()
        case .group(let name, let displayType):
            selection = .groups
            groups.openGroup(name: name, initialDisplayType: displayType?.scheduleDisplayType)
        case .lecturers:
            selection = .lecturers
            lecturers.reset()
        case .lector(let id, let displayType):
            selection = .lecturers
            lecturers.openLecturer(id: id, initialDisplayType: displayType?.scheduleDisplayType)
        case .settings:
            selection = .settings
        case .premiumClub:
            break
        case .initialScreen:
            handleInitialSelection()
        }
    }
}

private extension ScheduleDeeplinkDisplayType {
    var scheduleDisplayType: ScheduleDisplayType {
        switch self {
        case .continuous: .continuous
        case .compact: .compact
        case .exams: .exams
        }
    }
}
