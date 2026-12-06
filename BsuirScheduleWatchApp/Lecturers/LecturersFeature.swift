import Foundation
import ComposableArchitecture
import BsuirApi
import LoadableFeature
import ScheduleCore

@Reducer
struct LecturersFeature {
    @ObservableState
    struct State {
        var lecturerIdToOpen: Int?
        var lecturers: LoadingState<LoadedLecturersFeature.State> = .initial
        var path = StackState<ScheduleFeature.State>()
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
                if let id = state.lecturerIdToOpen {
                    state.lecturerIdToOpen = nil
                    state.openLecturer(id: id)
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

    mutating func openLecturer(id: Int) {
        if let lecturer = lecturers.loaded?.lecturers[id: id] {
            openLecturer(lecturer)
        } else {
            lecturerIdToOpen = id
        }
    }

    mutating private func openLecturer(_ lecturer: Employee) {
        reset()
        path.append(ScheduleFeature.State(source: .lector(lecturer), showMark: true))
    }
}
