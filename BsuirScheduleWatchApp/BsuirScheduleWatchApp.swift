import SwiftUI
import ComposableArchitecture
import BsuirCore
import Dependencies
import WatchKit
import BsuirUI
import Kingfisher
import Favorites
import ScheduleCore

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

            #if DEBUG
            if isTestingEnabled {
                $0.context = .preview
                $0.date.now = Date(timeIntervalSince1970: 1_699_857_200)
                $0.defaultAppStorage.set(["151003", "151005"], forKey: StorageKeys.favoriteGroupNamesKey)
                $0.defaultAppStorage.set([504394, 500570], forKey: StorageKeys.favoriteLecturerIDsKey)
                $0.defaultAppStorage.set(["group": ["name": "151004"]], forKey: StorageKeys.pinnedScheduleKey)
                $0.defaultAppStorage.setIsPremiumUser()
            }
            #endif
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

private extension WatchAppDelegate {
    var isTestingEnabled: Bool {
        CommandLine.arguments.contains("enable-testing")
    }
}
