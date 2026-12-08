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

struct PinnedScheduleWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: WidgetTimeline.pinnedSchedule.rawValue,
            provider: withDependencies {
                $0.defaultAppStorage = .asiliukShared
            } operation: {
                PinnedScheduleProvider()
            }
        ) { entry in
            PinnedScheduleWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("widget.pinned.displayName")
        .supportedFamilies(supportedFamilies)
        .description("widget.pinned.description")
    }

    #if os(iOS)
    private let supportedFamilies: [WidgetFamily] = [
        .systemSmall,
        .systemMedium,
        .systemLarge,
        .accessoryCircular,
        .accessoryRectangular,
        .accessoryInline,
    ]
    #elseif os(watchOS)
    private let supportedFamilies: [WidgetFamily] = [
        .accessoryCircular,
        .accessoryRectangular,
        .accessoryInline,
        .accessoryCorner,
    ]
    #endif
}

struct PinnedScheduleWidgetEntryView: View {
    let entry: PinnedScheduleEntry
    @Environment(\.widgetFamily) var size

    var body: some View {
        Group {
            switch size {
            case .systemSmall:
                PinnedScheduleWidgetSmallView(config: entry.config)
            case .systemMedium:
                PinnedScheduleWidgetMediumView(config: entry.config)
            case .systemLarge:
                PinnedScheduleWidgetLargeView(config: entry.config)
            case .systemExtraLarge:
                EmptyView()
            case .accessoryCircular:
                PinnedScheduleWidgetCircularView(config: entry.config)
            case .accessoryRectangular:
                PinnedScheduleWidgetRectangularView(config: entry.config)
            case .accessoryInline:
                PinnedScheduleWidgetInlineView(config: entry.config)
            case .accessoryCorner:
                PinnedScheduleWidgetCornerView(config: entry.config)
            case .systemExtraLargePortrait:
                EmptyView()
            @unknown default:
                EmptyView()
            }
        }
        .widgetURL(entry.config.deeplink)
    }
}

// MARK: - Previews

#if os(iOS)
#Preview("Pinned Schedule", as: .systemSmall) {
    PinnedScheduleWidget()
} timeline: {
    let entry = PinnedScheduleEntry.widgetPreview
    entry
    mutating(entry) { $0.config = .noSchedule(title: "101010", subgroup: 100) }
    mutating(entry) { $0.config = .failed(title: "1234", subgroup: 100, refresh: Date().addingTimeInterval(600)) }
    mutating(entry) { $0.config.content = .pairs() }
    mutating(entry) { $0.config = .noPinned() }
}
#endif
