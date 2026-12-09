import SwiftUI
import AppFeature
import BsuirCore
import BsuirApi
import BsuirUI
import ComposableArchitecture

@main
struct App: SwiftUI.App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            DebugAppView(appDelegate: appDelegate)
            #else
            AppView(store: appDelegate.store)
            #endif
        }
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            appDelegate.store.send(.appBecameActive)
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    private(set) lazy var store = Store(initialState: .init()) {
        AppFeature()
    }

    override init() {
        super.init()

        #if DEBUG
        if isTestingEnabled { disableAnimations() }
        #endif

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

        @Dependency(\.subgroupFilterService) var subgroupFilterService
        subgroupFilterService.migrateIfNeeded()

        @Dependency(\.cloudSyncService) var cloudSyncService
        cloudSyncService.load()

        @Dependency(\.pairFormDisplayService) var pairFormDisplayService
        pairFormDisplayService.start()

        @Dependency(\.userDefaultsWatchSync) var userDefaultsWatchSync
        userDefaultsWatchSync.start()
    }
}

private extension AppDelegate {
    var isTestingEnabled: Bool {
        CommandLine.arguments.contains("enable-testing")
    }
}

#if DEBUG
private struct DebugAppView: View {
    let appDelegate: AppDelegate

    var body: some View {
        if appDelegate.isWidgetsPreviewEnabled {
            ScheduleWidgetPreviews()
        } else {
            AppView(store: appDelegate.store)
        }
    }
}

private extension AppDelegate {
    var isWidgetsPreviewEnabled: Bool {
        CommandLine.arguments.contains("enable-widget-preview")
    }

    func disableAnimations() {
        UIView.setAnimationsEnabled(false)
        UIApplication.shared.keyWindow?.layer.speed = 100
    }
}

private extension UIApplication {
    var keyWindow: UIWindow? {
        // Get connected scenes
        return self.connectedScenes
            // Keep only active scenes, onscreen and visible to the user
            .filter { $0.activationState == .foregroundActive }
            // Keep only the first `UIWindowScene`
            .first(where: { $0 is UIWindowScene })
            // Get its associated windows
            .flatMap({ $0 as? UIWindowScene })?.windows
            // Finally, keep only the key window
            .first(where: \.isKeyWindow)
    }
}
#endif
