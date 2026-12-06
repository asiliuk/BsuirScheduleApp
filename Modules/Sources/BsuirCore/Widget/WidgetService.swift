import Foundation
import Dependencies
import WidgetKit

public enum WidgetTimeline: String, Sendable {
    case pinnedSchedule = "PinnedScheduleWidget"
    case examsSchedule = "ExamsScheduleWidget"
    case onlyExamsSchedule = "OnlyExamsScheduleWidget"
    case quickOpen = "QuickOpenApp"
}

public struct WidgetService {
    public let reloadAll: () -> Void
}

extension WidgetService {
    public static let noop = WidgetService(reloadAll: {})
}

// MARK: - Dependency

extension DependencyValues {
    public var widgetService: WidgetService {
        get { self[WidgetServiceKey.self] }
        set { self[WidgetServiceKey.self] = newValue }
    }
}

private enum WidgetServiceKey: DependencyKey {
    static let liveValue: WidgetService = {
        let widgetCenter = WidgetCenter.shared
        return WidgetService(
            reloadAll: { widgetCenter.reloadAllTimelines() }
        )
    }()

    static let previewValue = WidgetService.noop
    static let testValue = WidgetService.noop
}
