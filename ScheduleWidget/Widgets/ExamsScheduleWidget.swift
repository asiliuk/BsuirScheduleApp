import WidgetKit
import SwiftUI
import Intents
import BsuirApi
import BsuirUI
import BsuirCore
import ScheduleCore
import Combine
import StoreKit
import Dependencies

struct OnlyExamsScheduleWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: WidgetTimeline.onlyExamsSchedule.rawValue,
            provider: withDependencies {
                $0.defaultAppStorage = .asiliukShared
            } operation: {
                ExamsScheduleProvider(onlyExams: true)
            }
        ) { entry in
            ExamsScheduleWidgetEntryView(entry: entry)
        }
        .supportedFamilies(supportedFamilies)
        .contentMarginsDisabled()
        .configurationDisplayName(.widgetOnlyExamsDisplayName)
        .description(.widgetOnlyExamsDescription)
    }

    #if os(iOS)
    private let supportedFamilies: [WidgetFamily] = [
        .systemSmall,
        .systemMedium,
        .systemLarge,
        .accessoryRectangular,
        .accessoryCircular,
    ]
    #elseif os(watchOS)
    private let supportedFamilies: [WidgetFamily] = [
        .accessoryRectangular,
        .accessoryCircular,
    ]
    #endif
}

struct ExamsScheduleWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: WidgetTimeline.examsSchedule.rawValue,
            provider: withDependencies {
                $0.defaultAppStorage = .asiliukShared
            } operation: {
                ExamsScheduleProvider(onlyExams: false)
            }
        ) { entry in
            ExamsScheduleWidgetEntryView(entry: entry)
        }
        .supportedFamilies(supportedFamilies)
        .contentMarginsDisabled()
        .configurationDisplayName(.widgetExamsDisplayName)
        .description(.widgetExamsDescription)
    }

    #if os(iOS)
    private let supportedFamilies: [WidgetFamily] = [
        .systemSmall,
        .systemMedium,
        .systemLarge,
        .accessoryRectangular,
        .accessoryCircular,
    ]
    #elseif os(watchOS)
    private let supportedFamilies: [WidgetFamily] = [
        .accessoryRectangular,
        .accessoryCircular,
    ]
    #endif
}

struct ExamsScheduleWidgetEntryView: View {
    let entry: ExamsScheduleEntry
    @Environment(\.widgetFamily) var size

    var body: some View {
        Group {
            switch size {
            case .systemSmall:
                ExamsScheduleWidgetSmallView(config: entry.config)
            case .systemMedium:
                ExamsScheduleWidgetMediumView(config: entry.config)
            case .systemLarge:
                ExamsScheduleWidgetLargeView(config: entry.config)
            case .accessoryRectangular:
                ExamsScheduleWidgetRectangularView(config: entry.config)
            case .accessoryCircular:
                ExamsScheduleWidgetCircularView(config: entry.config)
            default:
                EmptyView()
            }
        }
        .widgetURL(entry.config.deeplink)
    }
}

// MARK: - Previews

#if os(iOS)
#Preview("Exams Schedule", as: .systemSmall) {
    ExamsScheduleWidget()
} timeline: {
    let entry = ExamsScheduleEntry.preview(onlyExams: false)
    entry
    mutating(entry) { $0.config.content = .exams() }
    mutating(entry) { $0.config = .noSchedule(title: "151004", subgroup: 100) }
    mutating(entry) { $0.config = .noPinned() }
}

#Preview("Only Exams Schedule", as: .systemSmall) {
    OnlyExamsScheduleWidget()
} timeline: {
    let entry = ExamsScheduleEntry.preview(onlyExams: true)
    entry
    mutating(entry) { $0.config.content = .exams() }
    mutating(entry) { $0.config = .noSchedule(title: "151004", subgroup: 100) }
    mutating(entry) { $0.config = .failed(title: "151004", subgroup: 100, refresh: .now.addingTimeInterval(45), timeline: .examsSchedule) }
    mutating(entry) { $0.config = .noPinned() }
}
#endif
