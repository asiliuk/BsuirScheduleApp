import SwiftUI
import ComposableArchitecture
import BsuirUI

struct ContinuousScheduleFeatureView: View {
    let store: StoreOf<ContinuousScheduleFeature>

    var body: some View {
        if store.days.isEmpty {
            ScheduleEmptyView()
        } else {
            ScrollViewReader { proxy in
                List {
                    ForEach(store.scope(\.days, action: \.days)) { store in
                        DaySectionFeatureView(
                            store: store,
                            showPairWeeks: false
                        )
                    }

                    LoadMoreView(store: store)
                }
                .onChange(of: store.relevantPairId) { _, id in
                    if let id {
                        proxy.scrollTo(id, anchor: .center)
                        store.send(.didScrollToPair)
                    }
                }
            }
            .task {
                await store.send(.task).finish()
            }
        }
    }
}

struct LoadMoreView: View {
    let store: StoreOf<ContinuousScheduleFeature>

    var body: some View {
        Group {
            if store.loadMore {
                ProgressView()
                    .id(store.days.count)
                    .task {
                        try? await Task.sleep(for: .milliseconds(300))
                        store.send(.loadMore)
                    }
            } else if !store.days.isEmpty {
                Text(.screenScheduleContinuousFinished)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .listRowBackground(EmptyView())
    }
}
