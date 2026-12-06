import WidgetKit
import SwiftUI

struct QuickOpenAppEntry: TimelineEntry {
    let date: Date
}

struct QuickOpenAppProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuickOpenAppEntry { .init(date: .now) }
    func getSnapshot(in context: Context, completion: @escaping (QuickOpenAppEntry) -> Void) {
        completion(.init(date: .now))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuickOpenAppEntry>) -> Void) {
        completion(Timeline(entries: [.init(date: .now)], policy: .never))
    }
}
