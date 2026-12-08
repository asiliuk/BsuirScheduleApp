import SwiftUI
import WidgetKit
import BsuirUI
import BsuirCore
import Deeplinking

struct QuickOpenAppWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetTimeline.quickOpen.rawValue, provider: QuickOpenAppProvider()) { _ in
            QuickOpenAppWidgetView()
                .widgetURL(deeplinkRouter.url(for: .initialScreen))
        }
        .configurationDisplayName("widget.quickOpen.displayName")
        .description("widget.quickOpen.description")
        .supportedFamilies(supportedFamilies)

    }

    #if os(iOS)
    private let supportedFamilies: [WidgetFamily] = [
        .accessoryCircular,
    ]
    #elseif os(watchOS)
    private let supportedFamilies: [WidgetFamily] = [
        .accessoryCircular,
        .accessoryInline,
        .accessoryCorner,
    ]
    #endif
}
