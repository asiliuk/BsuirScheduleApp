import SwiftUI
import ComposableArchitecture

struct ScheduleMarkFeatureView: View {
    @Bindable var store: StoreOf<ScheduleMarkFeature>

    var body: some View {
        VStack {
            if store.isPinned {
                Button("view.mark.unpin.title", systemImage: "pin.slash") {
                    store.send(.unpinButtonTapped)
                }
                .foregroundStyle(.red)
            } else {
                Button("view.mark.pin.title", systemImage: "pin") {
                    store.send(.pinButtonTapped)
                }
                .foregroundStyle(.red)
            }

            if store.isFavorite {
                Button("view.mark.unfavorite.title", systemImage: "star.slash") {
                    store.send(.unfavoriteButtonTapped)
                }
                .foregroundStyle(.yellow)
            } else {
                Button("view.mark.favorite.title", systemImage: "star") {
                    store.send(.favoriteButtonTapped)
                }
                .foregroundStyle(.yellow)
            }
        }
        .controlSize(.small)
        .accentColor(Color.clear)
        .alert($store.scope(\.alert, action: \.alert))
    }
}
