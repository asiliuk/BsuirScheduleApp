import Foundation
import SwiftUI
import ScheduleCore

public enum PairFilteringMode {
    case filter
    case keepingSubgroup(Int)
    case noFiltering
}

extension EnvironmentValues {
    @Entry public var pairFilteringMode: PairFilteringMode = .noFiltering
}

extension PairViewModel {
    public func isFiltered(by filteringMode: PairFilteringMode) -> Bool {
        switch filteringMode {
        case .filter: true
        case .keepingSubgroup(let keepSubgroup): subgroup != 0 && keepSubgroup != subgroup
        case .noFiltering: false
        }
    }
}
