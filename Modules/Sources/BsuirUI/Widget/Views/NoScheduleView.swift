import SwiftUI

struct NoScheduleView: View {
    var body: some View {
        combineTexts(.noScheduleSymbol, Text(.widgetScheduleNoSchedule), separator: " ")
            .foregroundColor(.secondary)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
}

struct NoExamsView: View {
    var body: some View {
        combineTexts(.noExamsSymbol, Text(.widgetScheduleNoExams), separator: " ")
            .foregroundColor(.secondary)
            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
    }
}

extension Text {
    static let noScheduleSymbol = Text(verbatim: "🧑‍🏫")
    static let noExamsSymbol = Text(verbatim: "🎓")
}
