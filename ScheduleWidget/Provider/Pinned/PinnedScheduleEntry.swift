import WidgetKit
import BsuirCore
import BsuirUI
import ScheduleCore
import Foundation
import Deeplinking

struct PinnedScheduleEntry: TimelineEntry {
    var date = Date()
    var relevance: TimelineEntryRelevance? = nil
    var config: PinnedScheduleWidgetConfiguration
}

extension PinnedScheduleEntry {
    static let placeholder = PinnedScheduleEntry(config: .placeholder)
    static let noPinned = PinnedScheduleEntry(config: .noPinned(deeplink: deeplinkRouter.url(for: .initialScreen)))
    static let premiumLocked = PinnedScheduleEntry(config: .noPinned(deeplink: deeplinkRouter.url(for: .pinned())))
    static let preview = PinnedScheduleEntry(config: .preview)

    static func noScheduleForPinned(title: String, subgroup: Int?) -> PinnedScheduleEntry {
        PinnedScheduleEntry(
            config: .noSchedule(
                deeplink: deeplinkRouter.url(for: .pinned()),
                title: title,
                subgroup: subgroup
            )
        )
    }

    static func pinnedFailed(title: String, subgroup: Int?, refresh: Date) -> PinnedScheduleEntry {
        PinnedScheduleEntry(
            config: .failed(
                deeplink: deeplinkRouter.url(for: .pinned()),
                title: title,
                subgroup: subgroup,
                refresh: refresh
            )
        )
    }
}
