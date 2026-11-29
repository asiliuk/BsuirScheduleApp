import SwiftUI
import Kingfisher

public struct Avatar: View {
    @ScaledMetric private var size: CGFloat
    public let url: URL?
    public let initials: String?

    public init(url: URL?, initials: String?, baseSize: CGFloat = 50) {
        self.url = url
        self.initials = initials
        _size = ScaledMetric(wrappedValue: baseSize, relativeTo: .body)
    }

    public var body: some View {
        KFImage(url)
            .loadDiskFileSynchronously()
            .cacheOriginalImage()
            .placeholder { UserPlaceholder(initials: initials) }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .clipShape(.circle)
            .overlay {
                Circle().strokeBorder(.background.opacity(0.3), lineWidth: 1)
            }
    }
}

private struct UserPlaceholder: View {
    let initials: String?

    var body: some View {
        (initials.map(Text.init(verbatim:)) ?? Text(Image(systemName: "photo")))
            .font(.headline)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.fill.secondary, in: .circle)
    }
}

#Preview {
    PairCell(
        from: "10:00",
        to: "11:30",
        interval: "10:00 - 11:30",
        subject: "POIT",
        weeks: nil,
        subgroup: nil,
        auditory: "101-2",
        note: "Don't forget your pants",
        form: .unknown,
        progress: .init(constant: 0),
        details: Avatar(url: URL(string: "https://google.com"), initials: nil)
    )
}
