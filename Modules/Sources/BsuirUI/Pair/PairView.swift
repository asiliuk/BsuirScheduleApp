import SwiftUI
import BsuirCore
import BsuirApi
import ScheduleCore
import Sharing
import WidgetKit

public struct PairBackgroundModifier: ViewModifier {
    public let cornerRadius: Double

    public init(cornerRadius: Double) {
        self.cornerRadius = cornerRadius
    }

    public func body(content: Content) -> some View {
        content
            .padding(.leading)
            .padding(.trailing, 4)
            .padding(.vertical, 8)
            .background(
                .background.secondary,
                in: RoundedRectangle(cornerRadius: cornerRadius)
            )
    }
}

public struct PairCell<Details: View>: View {
    var pair: PairView<Details>
    public init(
        from: String,
        to: String,
        interval: String,
        subject: String,
        weeks: String? = nil,
        subgroup: String? = nil,
        auditory: String,
        note: String? = nil,
        form: PairViewForm,
        progress: PairProgress,
        details: Details
    ) {
        self.pair = PairView(
            from: from,
            to: to,
            interval: interval,
            subject: subject,
            weeks: weeks,
            subgroup: subgroup,
            auditory: auditory,
            note: note,
            form: form,
            progress: progress,
            details: details
        )
    }

    public var body: some View {
        pair
            .modifier(PairBackgroundModifier(cornerRadius: backgroundCornerRadius))
    }

    var backgroundCornerRadius: Double {
        if #available(iOS 26, *) {
            16
        } else {
            8
        }
    }
}

public struct PairView<Details: View>: View {
    public enum Distribution {
        case vertical
        case horizontal
        case oneLine
        case oneLineVertical
    }

    public var from: String
    public var to: String
    public var interval: String
    public var subject: String?
    public var weeks: String?
    public var subgroup: String?
    public var auditory: String?
    public var note: String?
    public var form: PairViewForm
    @ObservedObject public var progress: PairProgress
    public var distribution: Distribution
    public var isCompact: Bool
    public var isCompactProgress: Bool
    public var spellForm: Bool
    public let details: Details
    @Environment(\.sizeCategory) var sizeCategory
    @Environment(\.accessibilityDifferentiateWithoutColor) var differentiateWithoutColor
    @SharedReader(.alwaysShowFormIcon) private var alwaysShowFormIcon
    @SharedReader(.pairFormColor(for: .lecture)) private var lectureColor
    @SharedReader(.pairFormColor(for: .practice)) var practiceColor
    @SharedReader(.pairFormColor(for: .lab)) var labColor
    @SharedReader(.pairFormColor(for: .exam)) var examColor
    @SharedReader(.pairFormColor(for: .consultation)) var consultationColor
    @SharedReader(.pairFormColor(for: .test)) var testColor
    @SharedReader(.pairFormColor(for: .unknown)) var unknownColor

    public init(
        from: String,
        to: String,
        interval: String,
        subject: String?,
        weeks: String? = nil,
        subgroup: String? = nil,
        auditory: String?,
        note: String? = nil,
        form: PairViewForm,
        progress: PairProgress,
        distribution: Distribution = .horizontal,
        isCompact: Bool = false,
        isCompactProgress: Bool = false,
        spellForm: Bool = false,
        details: Details
    ) {
        self.from = from
        self.to = to
        self.interval = interval
        self.subject = subject
        self.weeks = weeks
        self.subgroup = subgroup
        self.auditory = auditory
        self.note = note
        self.form = form
        self.progress = progress
        self.distribution = distribution
        self.isCompact = isCompact
        self.isCompactProgress = isCompactProgress
        self.spellForm = spellForm
        self.details = details
    }

    public var body: some View {
        HStack(spacing: 8) {

            switch (distribution, sizeCategory.isAccessibilityCategory) {
            case (.vertical, _), (.horizontal, true):
                VStack(alignment: .leading) {
                    HStack(spacing: 8) {
                        pairForm

                        VStack(alignment: .leading, spacing: 2) {
                            Text(interval)
                                .font(.system(.footnote, design: .monospaced))
                                .widgetAccentable()
                            title
                            subtitle
                        }

                        Spacer(minLength: 0).layoutPriority(-1)
                    }

                    if !isCompact { details }
                }

            case (.oneLine, _):
                timeInterval
                Text(verbatim: "|").bold().foregroundStyle(formColor)
                title
                Spacer(minLength: 0).layoutPriority(-1)

            case (.oneLineVertical, _):
                VStack(alignment: .leading) {
                    HStack(alignment: .firstLabelCenter, spacing: 8) {
                        Circle()
                            .frame(width: isCompactProgress ? 4 : 8)
                            .alignmentGuide(.firstLabelCenter) { $0[VerticalAlignment.center] }
                            .foregroundStyle(formColor)

                        VStack(alignment: .leading) {
                            Text(interval)
                                .font(.system(.footnote, design: .monospaced))
                                .widgetAccentable()
                                .alignmentGuide(.firstLabelCenter) { $0[VerticalAlignment.center] }
                            title
                        }

                        Spacer(minLength: 0).layoutPriority(-1)
                    }
                }

            case (.horizontal, false):
                timeInterval

                pairForm

                VStack(alignment: .leading) {
                    title
                    subtitle
                }

                Spacer(minLength: 0).layoutPriority(-1)

                details
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .ignore)
        .accessibility(label: combineTexts(
            subject.map { Text(verbatim: $0) },
            Text(form.name),
            progress.isNow ? Text(.viewPairViewAccessibilityLabel) : nil,
            Text(.viewPairViewAccessibilityFromTo(from, to)),
            weeks.map { Text(.viewPairViewAccessibilityWeeks($0)) },
            subgroup.map { Text(.viewPairViewAccessibilitySubgroup($0)) },
            auditory.map { Text(.viewPairViewAccessibilityAuditory($0)) },
            note.map { Text(verbatim: $0) }
        ) ?? Text(verbatim: ""))
        .listItemTint(formColor)
    }

    private var timeInterval: some View {
        VStack(alignment: .trailing) {
            Text(from).font(.system(isCompact ? .footnote : .callout, design: .monospaced))
            Text(to).font(.system(isCompact ? .caption2 : .footnote, design: .monospaced))
        }
    }

    private var pairForm: some View {
        PairFormIndicator(
            color: formColor,
            progress: progress.value,
            formIndicatorWidth: isCompactProgress ? 4 : 8
        )
        .widgetAccentable()
    }

    private var formColor: Color {
        switch form {
        case .lecture: lectureColor.color
        case .practice: practiceColor.color
        case .lab: labColor.color
        case .exam: examColor.color
        case .consultation: consultationColor.color
        case .test: testColor.color
        case .unknown: unknownColor.color
        }
    }

    private var title: some View {
        combineTexts(
            formText?.fontWeight(.light),
            subjectText,
            periodityText?.fontWeight(.light),
            separator: " "
        )
        .font(isCompact ? .subheadline : .headline)
        .lineLimit(2)
    }
    
    private var subtitle: some View {
        ZStack {
            if isCompact {
                combineTexts(auditoryText, noteText).lineLimit(distribution == .vertical ? 2 : 1)
            } else {
                VStack(alignment: .leading) {
                    auditoryText
                    noteText
                }
            }
        }
        .opacity(0.8)
        .font(isCompact ? .footnote : .callout)
    }
    
    private var formText: Text? {
        if spellForm || differentiateWithoutColor || alwaysShowFormIcon {
            return Text(Image(systemName: form.symbolName))
        } else {
            return nil
        }
    }

    private var subjectText: Text? {
        subject.map { Text($0).bold() }
    }

    private var periodityText: Text? {
        combineTexts(
            weeks.map { Text(Image(systemName: "calendar")) + Text(verbatim: $0) },
            subgroup.map { Text(Image(systemName: "person")) + Text(verbatim: $0) },
            separator: " "
        )?.foregroundColor(Color.primary.opacity(0.8))
    }

    private var auditoryText: Text? {
        auditory.map { Text($0) }
    }

    private var noteText: Text? {
        note.map { Text($0) }
    }
}

extension PairCell {
    public init(pair: PairViewModel, showWeeks: Bool, details: Details) {
        self.pair = PairView(pair: pair, showWeeks: showWeeks, details: details)
    }
}

extension PairView {
    public init(
        pair: PairViewModel,
        distribution: Distribution = .horizontal,
        isCompact: Bool = false,
        isCompactProgress: Bool = false,
        spellForm: Bool = false,
        showWeeks: Bool,
        details: Details
    ) {
        self.init(
            from: pair.from,
            to: pair.to,
            interval: pair.interval,
            subject: pair.subject,
            weeks: showWeeks ? pair.weeks : nil,
            subgroup: pair.subgroup == 0 ? nil : String(describing: pair.subgroup),
            auditory: pair.auditory,
            note: pair.note,
            form: pair.form.viewForm,
            progress: pair.progress,
            distribution: distribution,
            isCompact: isCompact,
            isCompactProgress: isCompactProgress,
            spellForm: spellForm,
            details: details
        )
    }
}

extension PairView where Details == EmptyView {
    public init(
        pair: PairViewModel,
        distribution: Distribution = .horizontal,
        isCompact: Bool = false,
        isCompactProgress: Bool = false,
        spellForm: Bool = false,
        showWeeks: Bool
    ) {
        self.init(
            pair: pair,
            distribution: distribution,
            isCompact: isCompact,
            isCompactProgress: isCompactProgress,
            spellForm: spellForm,
            showWeeks: showWeeks,
            details: Details()
        )
    }
}

private extension PairProgress {
    var isNow: Bool {
        value > 0 && value < 1
    }
}

private extension VerticalAlignment {
    struct FirstLabelCenter: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[VerticalAlignment.center]
        }
    }
    static let firstLabelCenter = VerticalAlignment(FirstLabelCenter.self)
}

struct PairView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ShimmeringPairPlaceholder()

            pair
                .previewDisplayName("Pair")
            
            mutating(pair) { $0.pair.isCompact = true }
                .previewDisplayName("Compact")
            
            mutating(pair) { $0.pair.distribution = .vertical; $0.pair.isCompact = true }
                .previewDisplayName("Vertical Compact")
            
            mutating(pair) { $0.pair.spellForm = true }
                .previewDisplayName("Spell Form")
            
            mutating(pair) { $0.pair.distribution = .vertical; $0.pair.isCompact = true; $0.pair.spellForm = true }
                .previewDisplayName("Vertical Compact Spell Form")
            
            mutating(pair) { $0.pair.weeks = nil; $0.pair.subgroup = nil }
                .previewDisplayName("No week No subgroup")
        }
        .previewLayout(.sizeThatFits)
        .background(Color.gray)
    }

    static let pair = PairCell(
        from: "10:00",
        to: "11:30",
        interval: "10:00-11:30",
        subject: "ОСиСП",
        weeks: "1,2",
        subgroup: "1",
        auditory: "101-1",
        note: "Пара проходит в подвале",
        form: .lab,
        progress: PairProgress(constant: 0),
        details: EmptyView()
    )
}
