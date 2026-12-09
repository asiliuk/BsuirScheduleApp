import Foundation
import Dependencies
import BsuirCore
import BsuirUI
import Favorites

extension UserDefaultsWatchSyncServiceKey: DependencyKey {
    public static let liveValue: any UserDefaultsWatchSyncService = {
        @Dependency(\.defaultAppStorage) var defaultAppStorage
        return UserDefaultsSyncEngine(defaults: defaultAppStorage, keys: StorageKeys.watchSyncKeys)
    }()
}

private extension StorageKeys {
    static var watchSyncKeys: Set<String> {
        let favoritesKeys = [
           pinnedScheduleKey,
           favoriteGroupNamesKey,
           favoriteLecturerIDsKey,
           freeLoveHighScoreKey,
           preferredSubgroupKey,
        ]

        let pairUIKeys = [pairFormAlwaysShowIconKey] + pairViewFormColorKeys

        return Set(favoritesKeys + pairUIKeys)
    }
}
