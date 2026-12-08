import SwiftUI
import BsuirCore
import ScheduleCore
import WidgetKit
import Sharing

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
                    PairDetailsView(
                        pair: pair,
                        spellForm: renderingMode != .fullColor
                    )
                }
            }
        }
        .containerBackground(.clear, for: .widget)
    }
}

private struct PairDetailsView: View {
    let pair: PairViewModel
    let spellForm: Bool
    @SharedReader private var pairFormColor: PairFormColor

    init(pair: PairViewModel, spellForm: Bool) {
        self.pair = pair
        self.spellForm = spellForm
        self._pairFormColor = SharedReader(.pairFormColor(for: pair.form.viewForm))
    }

    var body: some View {
        PairProgressView(progress: pair.progress) {
            VStack {
                pair.subject
                    .map(Text.init(verbatim:))?
                    .widgetAccentable()
                    .font(.system(size: 10))

                pair.auditory
                    .map(Text.init(verbatim:))
                    .font(.system(size: 8))
            }

        } label: {
            if spellForm {
                Text(Image(systemName: pair.form.symbolName))
                    .widgetAccentable(false)
            }
        }
        .tint(pairFormColor.color)
    }
}

private struct PairProgressView<Content: View, Label: View>: View {
    @ObservedObject var progress: PairProgress
    @ViewBuilder let content: () -> Content
    @ViewBuilder let label: () -> Label

    var body: some View {
        Gauge(value: progress.value) {
            label()
        } currentValueLabel: {
            content()
        }
        .gaugeStyle(.accessoryCircular)
    }
}
