import SwiftUI
import ScheduleCore
import WidgetKit

public struct PinnedScheduleWidgetRectangularView: View {
    var config: PinnedScheduleWidgetConfiguration

    @Environment(\.widgetRenderingMode) var renderingMode
    @Environment(\.showsWidgetContainerBackground) var showsBackground

    public init(config: PinnedScheduleWidgetConfiguration) {
        self.config = config
    }

    public var body: some View {
        Group {
            switch config.content {
            case .noPinned:
                NoPinnedScheduleView()
            case .noSchedule:
                NoScheduleView()
            case .failed(let refresh):
                ScheduleRequestFailedView(refresh: refresh, timeline: .pinnedSchedule)
            case .pairs(_, []):
                NoPairsView()
            case let .pairs(passed, upcoming):
                let pairs = PairsToDisplay(
                    passed: passed,
                    upcoming: upcoming,
                    maxVisibleCount: 1
                )
                
                ForEach(pairs.visible) { pair in
                    PairView(
                        pair: pair,
                        distribution: .vertical,
                        isCompact: true,
                        spellForm: renderingMode != .fullColor,
                        showWeeks: false
                    )
                }
            }
        }
        .containerBackground(.white, for: .widget)
        .environment(\.colorScheme, showsBackground ? .light : .dark)
    }
}
