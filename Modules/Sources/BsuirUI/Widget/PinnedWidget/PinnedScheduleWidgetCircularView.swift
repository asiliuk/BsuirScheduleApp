import SwiftUI
import BsuirCore
import ScheduleCore
import WidgetKit

public struct PinnedScheduleWidgetCircularView: View {
    var config: PinnedScheduleWidgetConfiguration

    @Environment(\.widgetRenderingMode) var renderingMode

    public init(config: PinnedScheduleWidgetConfiguration) {
        self.config = config
    }
    
    public var body: some View {
        ZStack {
            AccessoryWidgetBackground()

            switch config.content {
            case .noPinned:
                NoPinSymbol()
            case .noSchedule:
                Text.noScheduleSymbol
            case .failed:
                ScheduleRequestFailedSymbolView()
            case .pairs(_, []):
                Text.noPairsSymbol
            case let .pairs(passed, upcoming):
                let pairs = PairsToDisplay(
                    passed: passed,
                    upcoming: upcoming,
                    maxVisibleCount: 1
                )

                ForEach(pairs.visible) { pair in
                    CircularPairDetailsView(
                        pair: pair,
                        spellForm: renderingMode != .fullColor
                    )
                }
            }
        }
        .containerBackground(.clear, for: .widget)
    }
}
