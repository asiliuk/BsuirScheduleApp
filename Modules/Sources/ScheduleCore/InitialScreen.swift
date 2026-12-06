import Foundation
import BsuirApi

/// Initial screen to open for  user on app launch
public enum InitialScreen {
    case pinned(ScheduleSource)
    case group(name: String?)
    case lecturer(id: Int?)
}

extension InitialScreen {
    /// Determines tab and schedule to show based on premium state, pinned and user favorites
    public static func initial(
        isPremiumUser: Bool,
        pinned: ScheduleSource?,
        favoriteGroups: some Collection<String>,
        favoriteLecturers: some Collection<Int>
    ) -> Self {
        if let pinned, isPremiumUser {
            .pinned(pinned)
        } else if let pinned {
            .pinnedNonPremium(pinned)
        } else if let group = favoriteGroups.first {
            .group(name: group)
        } else if let lecturerId = favoriteLecturers.first {
            .lecturer(id: lecturerId)
        } else {
            .group(name: nil)
        }
    }

    private static func pinnedNonPremium(_ source: ScheduleSource) -> Self {
        switch source {
        case .group(let name):
            .group(name:name)
        case .lector(let employee):
            .lecturer(id: employee.id)
        }
    }
}
