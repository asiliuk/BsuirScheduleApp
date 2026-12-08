import SwiftUI

struct NoScheduleView: View {
    var body: some View {
        combineTexts(.noScheduleSymbol, Text(.widgetScheduleNoSchedule), separator: " ")
            .foregroundColor(.secondary)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
}

extension Text {
    static let noScheduleSymbol = Text(verbatim: "🧑‍🏫")
}

struct NoExamsView: View {
    var body: some View {
        Text(.widgetScheduleNoExams)
            .foregroundColor(.secondary)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
}

