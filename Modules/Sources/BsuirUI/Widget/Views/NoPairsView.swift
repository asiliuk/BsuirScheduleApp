import SwiftUI

struct NoPairsView: View {
    var body: some View {
        combineTexts(.noPairsSymbol, Text(.widgetScheduleEmpty), separator: " ")
            .foregroundColor(.secondary)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
}

extension Text {
    static let noPairsSymbol = Text(verbatim: "🤩")
}
