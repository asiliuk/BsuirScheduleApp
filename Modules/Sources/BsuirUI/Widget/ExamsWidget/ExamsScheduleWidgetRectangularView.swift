import SwiftUI
import ScheduleCore
import WidgetKit

public struct ExamsScheduleWidgetRectangularView: View {
    var config: ExamsScheduleWidgetConfiguration

    @Environment(\.widgetRenderingMode) var renderingMode
    @Environment(\.showsWidgetContainerBackground) var showsBackground
    @Environment(\.widgetContentMargins) var widgetContentMargins

    public init(config: ExamsScheduleWidgetConfiguration) {
        self.config = config
    }

    public var body: some View {
        Group {
            switch config.content {
            case .noPinned:
                NoPinnedScheduleView()
            case .noSchedule:
                NoExamsView()
            case .failed(let refresh, let timeline):
                ScheduleRequestFailedView(refresh: refresh, timeline: timeline)
            case .exams(days: []):
                NoPairsView()
            case .exams(let days):
                let exams = ExamsToDisplay(
                    days: days,
                    maxVisiblePairsCount: 1
                )

                ForEach(exams.visible, id: \.pair.id) { (date, pair) in
                    PairView(
                        pair: pair.withInterval { original in
                            guard let date else { return original }
                            return "\(date.formatted(.extraCompactExamDay)) \(original)"
                        },
                        distribution: .vertical,
                        isCompact: true,
                        spellForm: renderingMode != .fullColor,
                        showWeeks: false
                    )
                }
            }
        }
        .containerBackground(.white, for: .widget)
        .padding(widgetContentMargins)
        .environment(\.colorScheme, showsBackground ? .light : .dark)
    }
}

private extension PairViewModel {
    func withInterval(_ update: (String) -> String) -> PairViewModel {
        var copy = self
        copy.interval = update(copy.interval)
        return copy
    }
}
