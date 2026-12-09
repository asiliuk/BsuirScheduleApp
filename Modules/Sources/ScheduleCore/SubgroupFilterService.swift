import Foundation
import Dependencies
import BsuirCore

extension DependencyValues {
    public var subgroupFilterService: SubgroupFilterService {
        get { self[SubgroupFilterServiceKey.self] }
        set { self[SubgroupFilterServiceKey.self] = newValue }
    }
}

public struct SubgroupFilterService {
    public var preferredSubgroup: @Sendable (_ source: ScheduleSource) -> PersistedValue<Int?>
    public var migrateIfNeeded: @Sendable () -> Void
}

private enum SubgroupFilterServiceKey: DependencyKey {
    static let liveValue: SubgroupFilterService = {
        @Dependency(\.widgetService) var widgetService
        @Dependency(\.pinnedScheduleService) var pinnedScheduleService
        @Dependency(\.defaultAppStorage) var storage
        return .live(
            widgetService: widgetService,
            pinnedScheduleService: pinnedScheduleService,
            storage: UncheckedSendable(storage)
        )
    }()
    
    static let previewValue = SubgroupFilterService(
        preferredSubgroup: { _ in .constant(1) },
        migrateIfNeeded: {}
    )
}

// MARK: - Live

private extension SubgroupFilterService {
    static func live(
        widgetService: WidgetService,
        pinnedScheduleService: PinnedScheduleService,
        storage: UncheckedSendable<UserDefaults>
    ) -> Self {
        return SubgroupFilterService(
            preferredSubgroup: { [storage] source in
                return storage.wrappedValue
                    .persistedDictionary(forKey: StorageKeys.preferredSubgroupKey)
                    .mapWihCurrent(
                        fromValue: { subgroups in
                            guard let subgroup = subgroups?[source.subgroupKey] as? Int, subgroup != 0 else { return nil }
                            return subgroup
                        },
                        toValue: { subgroup, subgroups in
                            var copy = subgroups ?? [:]
                            copy[source.subgroupKey] = subgroup == 0 ? nil : subgroup
                            return copy
                        }
                    )
                    .onDidSet {
                        guard pinnedScheduleService.currentSchedule() == source else { return }
                        widgetService.reloadAll()
                    }
            },
            migrateIfNeeded: { [storage] in
                let defaults = storage.wrappedValue
                let suffix = "-preferred-subgroup"

                // Keep anything already migrated (makes the function safe to run repeatedly)
                var merged = defaults.dictionary(forKey: StorageKeys.preferredSubgroupKey) as? [String: Int] ?? [:]
                var oldKeys: [String] = []

                for (key, value) in defaults.dictionaryRepresentation() {
                    guard key.hasSuffix(suffix), let subgroup = value as? Int else { continue }

                    let id = String(key.dropLast(suffix.count))
                    guard !id.isEmpty else { continue }

                    if merged[id] == nil {
                        merged[id] = subgroup
                    }
                    oldKeys.append(key)
                }

                guard !oldKeys.isEmpty else { return }

                defaults.set(merged, forKey: StorageKeys.preferredSubgroupKey)
                oldKeys.forEach { defaults.removeObject(forKey: $0) }
            }
        )
    }
}

extension StorageKeys {
    public static let preferredSubgroupKey = "preferred-subgroups"
}

private extension ScheduleSource {
    var subgroupKey: String {
        switch self {
        case .group(let name): "group-\(name)"
        case .lector(let employee): "lector-\(employee.id)"
        }
    }
}
