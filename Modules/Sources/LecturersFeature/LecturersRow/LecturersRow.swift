import Foundation
import BsuirApi
import ScheduleFeature
import EntityScheduleFeature
import ComposableArchitecture

@Reducer
public struct LecturersRow {
    @ObservableState
    public struct State: Identifiable {
        public var id: Int { lector.id }
        public let lector: Employee

        var fullName: String { lector.fio }
        var initials: String { lector.initials }
        var imageUrl: URL? { lector.actualPhotoLink }

        var subtitle: String? {
            lector.academicDepartment?.joined(separator: " · ")
        }

        var subtitle2: String? {
            [lector.degree, lector.rank]
                .compacted()
                .joined(separator: ", ")

        }

        var mark: MarkedScheduleActionsFeature.State

        @ObservationStateIgnored
        var schedule: EntityScheduleFeatureV2.State

        init(lector: Employee) {
            self.lector = lector
            self.mark = .init(source: .lector(lector))
            self.schedule = .lector(.init(lector: lector))
        }
    }

    public enum Action {
        case mark(MarkedScheduleActionsFeature.Action)
    }

    public var body: some ReducerOf<Self> {
        Scope(state: \.mark, action: \.mark) {
            MarkedScheduleActionsFeature()
        }
    }
}
