import SwiftUI
import ScheduleCore
import Sharing

struct CircularPairDetailsView: View {
    let pair: PairViewModel
    let spellForm: Bool
    @SharedReader private var pairFormColor: PairFormColor

    init(pair: PairViewModel, spellForm: Bool) {
        self.pair = pair
        self.spellForm = spellForm
        self._pairFormColor = SharedReader(.pairFormColor(for: pair.form.viewForm))
    }

    var body: some View {
        PairProgressGaugeView(progress: pair.progress) {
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

private struct PairProgressGaugeView<Content: View, Label: View>: View {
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
