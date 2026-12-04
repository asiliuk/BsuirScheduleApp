import SwiftUI
import ComposableArchitecture
import BsuirCore
import Dependencies
import WatchKit
import BsuirUI
import Kingfisher

@main
struct BsuirScheduleWatchApp: App {
    @WKApplicationDelegateAdaptor private var appDelegate: WatchAppDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(store: appDelegate.store)
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            appDelegate.store.send(.appBecameActive)
        }
    }
}


final class WatchAppDelegate: NSObject, WKApplicationDelegate {
    private(set) lazy var store = Store(initialState: RootFeature.State()) {
        RootFeature()
    }

    override init() {
        super.init()

        prepareDependencies {
            $0.imageCache = .default
            $0.defaultAppStorage = .asiliukShared
        }

        @Dependency(\.productsService) var productsService
        productsService.load()

        @Dependency(\.cloudSyncService) var cloudSyncService
        cloudSyncService.load()

        @Dependency(\.userDefaultsWatchSync) var userDefaultsWatchSync
        userDefaultsWatchSync.start()
    }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        @Dependency(\.userDefaultsWatchSync) var userDefaultsWatchSync
        userDefaultsWatchSync.handle(backgroundTasks)
    }
}
