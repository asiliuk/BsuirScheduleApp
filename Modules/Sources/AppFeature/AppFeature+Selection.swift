import Foundation
import Favorites
import ScheduleCore

extension AppFeature.State {
    mutating func handleInitialScreen(_ screen: InitialScreen) {
        switch screen {
        case .pinned(let source):
            selection = .pinned
            pinnedTab.show(pinned: source)
        case .group(let name):
            selection = .groups
            if let name {
                groups.openGroup(named: name)
            } else {
                groups.reset()
            }
        case .lecturer(let id):
            selection = .lecturers
            if let id {
                lecturers.openLector(id: id)
            } else {
                lecturers.reset()
            }
        }
    }

    mutating func updateSelection(_ newValue: CurrentSelection) {
        guard newValue == selection else {
            selection = newValue
            return
        }

        // Handle tap on already selected tab
        switch newValue {
        case .pinned:
            pinnedTab.reset()
        case .groups:
            groups.reset()
        case .lecturers:
            lecturers.reset()
        case .settings:
            settings.reset()
        }
    }
}
