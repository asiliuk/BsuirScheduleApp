import Foundation
import WhatsNewKit
import BsuirUI
import Dependencies

extension WhatsNew {
    static let version370 = WhatsNew(
        version: "3.7.0",
        title: "v3.7",
        features: [
            WhatsNew.Feature(
                image: .init(systemName: "applewatch.case.sizes", foregroundColor: .blue),
                localizedTitle: "screen.settings.whatsNew.3_7.watch.title",
                localizedSubtitle: "screen.settings.whatsNew.3_7.watch.subtitle"
            ),
            WhatsNew.Feature(
                image: .init(systemName: "ipad.landscape.and.iphone", foregroundColor: .indigo),
                localizedTitle: "screen.settings.whatsNew.3_7.layout.title",
                localizedSubtitle: "screen.settings.whatsNew.3_7.layout.subtitle"
            ),
            WhatsNew.Feature(
                image: .init(systemName: "widget.small.badge.plus", foregroundColor: .green),
                localizedTitle: "screen.settings.whatsNew.3_7.quick_widget.title",
                localizedSubtitle: "screen.settings.whatsNew.3_7.quick_widget.subtitle"
            ),
        ],
        primaryAction: .init(localizedTitle: "screen.settings.whatsNew.button.gotIt")
    )
}
