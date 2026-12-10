import SwiftUI
import BsuirCore
import ScheduleCore
import WidgetKit
import Sharing

public struct ExamsScheduleWidgetCircularView: View {
    var config: ExamsScheduleWidgetConfiguration

    @Environment(\.widgetRenderingMode) var renderingMode

    public init(config: ExamsScheduleWidgetConfiguration) {
        self.config = config
    }
    
    public var body: some View {
        ZStack {
            AccessoryWidgetBackground()

            switch config.content {
            case .noPinned:
                NoPinSymbol()
            case .noSchedule:
                Text.noExamsSymbol
            case .failed:
                ScheduleRequestFailedSymbolView()
            case .exams(days: []):
                Text.noPairsSymbol
            case let .exams(days):
                let exams = ExamsToDisplay(
                    days: days,
                    maxVisiblePairsCount: 1
                )

                ForEach(exams.visible, id: \.pair.id) { (date, pair) in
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
