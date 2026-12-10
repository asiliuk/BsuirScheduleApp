import Foundation
import ComposableArchitecture
import BsuirApi
import LoadableFeature
import ScheduleCore

@Reducer
struct LecturersFeature {
    @ObservableState
    struct State {
        var lecturers: LoadingState<LoadedLecturersFeature.State> = .initial
        var path = StackState<ScheduleFeature.State>()

        fileprivate var lecturerToOpen: (id: Int, initialDisplayType: ScheduleDisplayType?)?
    }

    enum Action {
        case lecturers(LoadingActionOf<LoadedLecturersFeature>)
        case path(StackActionOf<ScheduleFeature>)
    }

    @Dependency(\.apiClient) var apiClient

    var body: some Reducer<State, Action> {
        Reduce { state, action in
            switch action {
            case .lecturers(.fetchFinished):
                if let (id, initialDisplayType) = state.lecturerToOpen {
                    state.lecturerToOpen = nil
                    state.openLecturer(id: id, initialDisplayType: initialDisplayType)
                }
                return .none
            case .lecturers(.loaded(.delegate(let action))):
                switch action {
                case .showLecturerSchedule(let lecturer):
                    state.path.append(ScheduleFeature.State(source: .lector(lecturer), showMark: true))
                    return .none
                }
            case .path, .lecturers:
                return .none
            }
        }
        .load(state: \.lecturers, action: \.lecturers) { _, isRefresh in
            let lecturers = try await apiClient.lecturers(isRefresh)
            return LoadedLecturersFeature.State(lecturers: lecturers)
        } loaded: {
            LoadedLecturersFeature()
        }
        .forEach(\.path, action: \.path) {
            ScheduleFeature()
        }
    }
}

// MARK: - Navigation

extension LecturersFeature.State {
    mutating func reset() {
        path.removeAll()
    }

    mutating func openLecturer(id: Int, initialDisplayType: ScheduleDisplayType? = nil) {
        if let lecturer = lecturers.loaded?.lecturers[id: id] {
            openLecturer(lecturer, initialDisplayType: initialDisplayType)
        } else {
            lecturerToOpen = (id, initialDisplayType)
        }
    }

    mutating private func openLecturer(_ lecturer: Employee, initialDisplayType: ScheduleDisplayType?) {
        reset()
        path.append(
            ScheduleFeature.State(
                source: .lector(lecturer),
                showMark: true,
                initialDisplayType: initialDisplayType
            )
        )
    }
}
