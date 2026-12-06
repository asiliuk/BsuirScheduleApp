import Foundation
import ComposableArchitecture

extension AlertState where Action == Never {
    public static let clearCache = AlertState {
        TextState(.alertClearCacheTitle)
    } message: {
        TextState(.alertClearCacheMessage)
    }

    public static let clearWhatsNew = AlertState {
        TextState(.alertClearWhatsNewCacheTitle)
    } message: {
        TextState(.alertClearWhatsNewCacheMessage)
    }

    public static let reloadWidgets = AlertState {
        TextState(.alertReloadWidgetsTitle)
    } message: {
        TextState(.alertReloadWidgetsMessage)
    }
}
