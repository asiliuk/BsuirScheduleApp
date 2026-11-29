import SwiftUI
import ComposableArchitecture

struct FreeLoveView: View {
    let store: StoreOf<FreeLoveFeature>

    var body: some View {
        VStack {
            Image(systemName: "heart.fill")
                .imageScale(.large)
                .foregroundStyle(.tint)
                .tint(.pink)

            Text("Current: \(store.counter)")
            Text("High score: \(store.highScore)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            Button("+") { store.send(.incrementButtonTapped) }
        }
        .padding()
        .navigationTitle(Text(verbatim: "Free love"))
    }
}

#Preview {
    FreeLoveView(store: .init(initialState: .init(), reducer: { FreeLoveFeature() }))
}
