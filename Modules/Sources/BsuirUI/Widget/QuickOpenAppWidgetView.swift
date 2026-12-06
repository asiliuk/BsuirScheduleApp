import SwiftUI
import BsuirCore
import ScheduleCore
import WidgetKit

public struct QuickOpenAppWidgetView: View {
    public init() {}
    public var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image.symbolBsuirLogo
                .symbolRenderingMode(.monochrome)
                .font(.system(size: 30))
                .widgetAccentable()
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}
