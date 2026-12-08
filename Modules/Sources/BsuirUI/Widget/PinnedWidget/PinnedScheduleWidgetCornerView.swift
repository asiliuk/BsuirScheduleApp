import SwiftUI
import ScheduleCore
import Sharing

public struct PinnedScheduleWidgetCornerView: View {
    var config: PinnedScheduleWidgetConfiguration

    public init(config: PinnedScheduleWidgetConfiguration) {
        self.config = config
    }
    
    public var body: some View {
        Group {
            switch config.content {
            case .noPinned:
                NoPinSymbol().widgetLabel(.widgetNoPinnedTitle)

            case .noSchedule:
                Text.noScheduleSymbol.widgetLabel(.widgetScheduleNoSchedule)

            case .failed:
                ScheduleRequestFailedSymbolView().widgetLabel(.widgetFailedTitle)

            case .pairs(_, []):
                Text.noPairsSymbol.widgetLabel(.widgetScheduleEmpty)

            case let .pairs(passed, upcoming):
                let pairs = PairsToDisplay(
                    passed: passed,
                    upcoming: upcoming,
                    maxVisibleCount: 1
                )

                if let pair = pairs.visible.last {
                    CornerView(pair: pair)
                }
            }
        }
        .widgetCurvesContent()
    }
}

private struct CornerView: View {
    let pair: PairViewModel
    @SharedReader private var pairFormColor: PairFormColor

    init(pair: PairViewModel) {
        self.pair = pair
        self._pairFormColor = SharedReader(.pairFormColor(for: pair.form.viewForm))
    }

    var body: some View {
        Text(verbatim: pair.subject ?? "")
            .widgetLabel {
                PairProgressView(progress: pair.progress)
                    .tint(pairFormColor.color)
            }
    }
}

private struct PairProgressView: View {
    @ObservedObject var progress: PairProgress

    var body: some View {
        Gauge(value: progress.value) {
            Text(verbatim: "")
        }
    }
}
