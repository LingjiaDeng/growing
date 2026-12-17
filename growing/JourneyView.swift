import SwiftUI

// MARK: - Journey: one winding road of every CDC milestone, level 1 at the bottom

/// One age band on the road, e.g. Level 1 = "0–2 Months" (the CDC's 2-month milestones).
struct JourneyLevel: Identifiable {
    let number: Int
    let fromMonths: Int
    let toMonths: Int
    let milestones: [Milestone]

    var id: Int { number }

    /// "0–2 Months", "18–24 Months", "2–2½ Years", "4–5 Years"
    var rangeLabel: String {
        if toMonths <= 24 { return "\(fromMonths)–\(toMonths) Months" }
        return "\(Self.years(fromMonths))–\(Self.years(toMonths)) Years"
    }

    private static func years(_ months: Int) -> String {
        months % 12 == 0 ? "\(months / 12)" : "\(months / 12)½"
    }

    /// All milestones grouped by CDC age, every area together, youngest first.
    static let all: [JourneyLevel] = {
        let ages = Array(Set(MilestoneData.all.map(\.ageMonths))).sorted()
        return ages.enumerated().map { i, age in
            JourneyLevel(number: i + 1,
                         fromMonths: i == 0 ? 0 : ages[i - 1],
                         toMonths: age,
                         milestones: MilestoneData.all.filter { $0.ageMonths == age })
        }
    }()
}

/// Roadmap palette: soft sage meadow and a cream road (muted, Morandi-style).
private extension Color {
    static let roadGlow = Color(light: 0xF3F5EA, dark: UIColor(hex: 0x2B3328))
    static let road = Color(light: 0xFBF4E8, dark: UIColor(hex: 0x3B3A30))
    static let roadDash = Color(light: 0xEBCDB0, dark: UIColor(hex: 0x6A604C))
    static let stepDone = Color(light: 0x86A07A, dark: UIColor(hex: 0x7E9A72))
    static let stepRing = Color(light: 0xB8957A, dark: UIColor(hex: 0xA88A72))
    static let levelTag = Color(light: 0xE0906C, dark: UIColor(hex: 0xC98262))
    static let bubble = Color(light: 0xFFF9F0, dark: UIColor(hex: 0x2E2D26))
}

/// Where everything sits on the road. y grows downward like SwiftUI, but the
/// road is laid out from the bottom (level 1) up.
private struct RoadLayout {
    struct Step { let milestone: Milestone; let point: CGPoint }
    struct Marker { let level: JourneyLevel; let point: CGPoint }

    let width: CGFloat
    let height: CGFloat
    let steps: [Step]
    let markers: [Marker]
    let finish: CGPoint

    static let bottomPad: CGFloat = 130   // room above the tab bar
    static let markerGap: CGFloat = 175
    static let stepGap: CGFloat = 84
    static let topPad: CGFloat = 260      // finish flag + note

    /// The road's centre line: a gentle S-curve.
    static func x(_ fromBottom: CGFloat, width: CGFloat) -> CGFloat {
        width / 2 + width * 0.27 * sin(fromBottom / 520 * 2 * .pi)
    }

    init(width: CGFloat, levels: [JourneyLevel]) {
        self.width = width
        var b = Self.bottomPad          // distance from the bottom edge
        var rawSteps: [(Milestone, CGFloat)] = []
        var rawMarkers: [(JourneyLevel, CGFloat)] = []
        for level in levels {
            b += Self.markerGap / 2
            rawMarkers.append((level, b))
            b += Self.markerGap / 2
            for m in level.milestones {
                rawSteps.append((m, b))
                b += Self.stepGap
            }
        }
        b += 40
        let finishB = b
        height = b + Self.topPad
        let h = height
        func point(_ fromBottom: CGFloat) -> CGPoint { CGPoint(x: Self.x(fromBottom, width: width), y: h - fromBottom) }
        steps = rawSteps.map { Step(milestone: $0.0, point: point($0.1)) }
        markers = rawMarkers.map { Marker(level: $0.0, point: point($0.1)) }
        finish = point(finishB)
    }

    /// The road from below the first level to the finish flag.
    var road: Path {
        Path { p in
            var b: CGFloat = 0
            p.move(to: CGPoint(x: Self.x(b, width: width), y: height - b))
            while b < height - finish.y {
                b += 6
                p.addLine(to: CGPoint(x: Self.x(b, width: width), y: height - b))
            }
        }
    }
}

struct JourneyView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(AppRouter.self) private var router

    private let levels = JourneyLevel.all

    /// The first milestone, from the bottom of the road, the child hasn't reached yet.
    private var nextMilestone: Milestone? {
        levels.lazy.flatMap(\.milestones).first { !store.isAchieved($0) }
    }

    private var currentLevel: JourneyLevel? {
        guard let next = nextMilestone else { return levels.last }
        return levels.first { $0.milestones.contains(next) }
    }

    var body: some View {
        GeometryReader { geo in
            let layout = RoadLayout(width: geo.size.width, levels: levels)
            ScrollViewReader { proxy in
                ScrollView {
                    road(layout)
                }
                .defaultScrollAnchor(.bottom)
                .scrollIndicators(.hidden)
                .task {
                    // Wait a frame so the road is laid out before scrolling to the next step.
                    try? await Task.sleep(for: .milliseconds(50))
                    scrollToNext(proxy, animated: false)
                }
            }
        }
        .meadowBackground()
        .overlay(alignment: .top) { header }
        .sensoryFeedback(.success, trigger: store.achieved.count)
    }

    // MARK: Road

    private func road(_ layout: RoadLayout) -> some View {
        let nextID = nextMilestone?.id
        return ZStack(alignment: .topLeading) {
            Meadow(layout: layout)

            // The road: a soft glow, the cream road, then a dashed centre line.
            layout.road
                .stroke(Color.roadGlow, style: StrokeStyle(lineWidth: 58, lineCap: .round, lineJoin: .round))
            layout.road
                .stroke(Color.road, style: StrokeStyle(lineWidth: 46, lineCap: .round, lineJoin: .round))
            layout.road
                .stroke(Color.roadDash, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [12, 12]))

            ForEach(layout.markers, id: \.level.id) { marker in
                LevelMarker(level: marker.level, done: store.count(in: marker.level.milestones))
                    .position(marker.point)
            }

            ForEach(layout.steps, id: \.milestone.id) { step in
                let m = step.milestone
                StepButton(milestone: m, achieved: store.isAchieved(m), isNext: m.id == nextID) {
                    router.card = m
                }
                .position(step.point)
                .zIndex(m.id == nextID ? 2 : 1)
            }

            // Scroll targets. `.position` makes a step fill the whole road, so scrollTo
            // needs these 1-point markers placed by padding, with ids of their own
            // (the ForEach above already uses the milestone ids).
            ForEach(layout.steps, id: \.milestone.id) { step in
                Color.clear
                    .frame(width: 1, height: 1)
                    .id(Self.anchorID(step.milestone.id))
                    .padding(.leading, step.point.x)
                    .padding(.top, step.point.y)
                    .allowsHitTesting(false)
            }

            FinishFlag(allDone: nextID == nil)
                .position(x: layout.finish.x, y: layout.finish.y - 30)

            Text("Milestones from the CDC's “Learn the Signs. Act Early.” program. Every child grows at their own pace. Talk to your pediatrician if you have concerns.")
                .font(.brand(.footnote))
                .foregroundStyle(Color.muted)
                .multilineTextAlignment(.center)
                .frame(width: min(layout.width - 64, 340))
                .position(x: layout.width / 2, y: 120)
        }
        .frame(width: layout.width, height: layout.height)
    }

    private static func anchorID(_ milestoneID: String) -> String { "anchor-" + milestoneID }

    // MARK: Header

    private var header: some View {
        let total = MilestoneData.all.count
        let done = store.achieved.count
        return HStack(spacing: 12) {
            if let level = currentLevel {
                VStack(alignment: .leading, spacing: 1) {
                    Text("LEVEL \(level.number)")
                        .font(.brand(.caption2, .heavy))
                        .foregroundStyle(Color.levelTag)
                    Text(level.rangeLabel)
                        .font(.brand(.headline, .bold))
                        .foregroundStyle(Color.ink)
                }
            }
            Spacer()
            ProgressView(value: Double(done), total: Double(max(total, 1)))
                .tint(Color.stepDone)
                .frame(width: 80)
            Text("\(done)/\(total)")
                .font(.brand(.subheadline, .bold).monospacedDigit())
                .foregroundStyle(Color.muted)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: Capsule())
        .padding(.horizontal, 16)
        .padding(.top, 6)
    }

    private func scrollToNext(_ proxy: ScrollViewProxy, animated: Bool) {
        guard let next = nextMilestone?.id else { return }
        let id = Self.anchorID(next)
        if animated {
            withAnimation { proxy.scrollTo(id, anchor: .center) }
        } else {
            proxy.scrollTo(id, anchor: .center)
        }
    }
}

// MARK: - Road pieces

/// One milestone on the road: a ring until reached, then a green check.
private struct StepButton: View {
    let milestone: Milestone
    let achieved: Bool
    let isNext: Bool
    let action: () -> Void

    var body: some View {
        let size: CGFloat = isNext ? 60 : 46
        Button(action: action) {
            ZStack {
                if achieved {
                    Circle().fill(Color.stepDone)
                    Image(systemName: "checkmark")
                        .font(.system(size: size * 0.4, weight: .heavy))
                        .foregroundStyle(.white)
                } else {
                    Circle().fill(Color.bubble)
                    Circle().strokeBorder(isNext ? milestone.category.color : Color.stepRing, lineWidth: isNext ? 5 : 4)
                    Image(systemName: milestone.category.symbol)
                        .font(.system(size: size * 0.34, weight: .bold))
                        .foregroundStyle(milestone.category.color.opacity(isNext ? 1 : 0.75))
                }
            }
            .frame(width: size, height: size)
            .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
            .background {
                if isNext {
                    Circle().fill(milestone.category.color.opacity(0.25)).frame(width: size + 18, height: size + 18)
                }
            }
            .contentShape(Circle())
        }
        .buttonStyle(StepPressStyle())
        .overlay(alignment: .top) {
            if isNext {
                NextBubble(color: milestone.category.shade)
                    .fixedSize()
                    .offset(y: -44)
            }
        }
        .accessibilityLabel(milestone.text)
        .accessibilityValue(achieved ? "Reached" : isNext ? "Next" : "Not yet")
        .accessibilityHint("Opens Theory, Practice, Wear and Play")
    }
}

private struct StepPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// The "Level 1 / 0–2 Months" speech bubble where each age band starts.
private struct LevelMarker: View {
    let level: JourneyLevel
    let done: Int

    var body: some View {
        let total = level.milestones.count
        let complete = done == total
        VStack(spacing: 4) {
            Text(level.rangeLabel.replacingOccurrences(of: " ", with: "\n", options: [], range: level.rangeLabel.range(of: " ")))
                .font(.brand(.title2, .heavy))
                .foregroundStyle(Color(light: 0x4A3A30, dark: .label))
                .multilineTextAlignment(.center)
                .lineSpacing(-2)
            Label("\(done)/\(total)", systemImage: complete ? "checkmark.seal.fill" : "star.fill")
                .font(.brand(.caption, .bold).monospacedDigit())
                .foregroundStyle(complete ? Color.stepDone : Color.muted)
        }
        .padding(.horizontal, 22)
        .padding(.top, 22)
        .padding(.bottom, 12)
        .background(
            Ellipse()
                .fill(Color.bubble)
                .shadow(color: .black.opacity(0.10), radius: 8, y: 3)
        )
        .overlay(alignment: .topLeading) {
            Text("Level \(level.number)")
                .font(.brand(.subheadline, .heavy))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(Capsule().fill(Color.levelTag))
                .offset(x: -6, y: -14)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Level \(level.number), \(level.rangeLabel), \(done) of \(total) reached")
    }
}

/// Flag at the top of the road (5 years).
private struct FinishFlag: View {
    let allDone: Bool

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: allDone ? "trophy.fill" : "flag.checkered")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(allDone ? Color.levelTag : Color.stepRing)
                .frame(width: 64, height: 64)
                .background(Circle().fill(Color.bubble).shadow(color: .black.opacity(0.1), radius: 6, y: 2))
            Text(allDone ? "All milestones reached!" : "5 years")
                .font(.brand(.subheadline, .bold))
                .foregroundStyle(Color.muted)
        }
    }
}

/// Little leaves and flowers in the grass, on the side away from the road.
private struct Meadow: View {
    let layout: RoadLayout

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(0..<Int(layout.height / 150), id: \.self) { i in
                let y = layout.height - CGFloat(i) * 150 - 60
                let roadX = RoadLayout.x(layout.height - y, width: layout.width)
                let leftSide = roadX > layout.width / 2
                let x = leftSide ? CGFloat(28 + (i * 37) % 40) : layout.width - CGFloat(28 + (i * 37) % 40)
                decoration(i)
                    .position(x: x, y: y)
            }
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func decoration(_ i: Int) -> some View {
        switch i % 3 {
        case 0:
            Image(systemName: "camera.macro")
                .font(.system(size: 22))
                .foregroundStyle(Color(light: 0xE3C268, dark: UIColor(hex: 0x9C8748)))
        case 1:
            HStack(spacing: -4) {
                Image(systemName: "leaf.fill").rotationEffect(.degrees(-30))
                Image(systemName: "leaf.fill").rotationEffect(.degrees(20)).scaleEffect(0.8)
            }
            .font(.system(size: 20))
            .foregroundStyle(Color(light: 0x9DB58C, dark: UIColor(hex: 0x4E6146)))
        default:
            Image(systemName: "leaf.fill")
                .font(.system(size: 16))
                .rotationEffect(.degrees(40))
                .foregroundStyle(Color(light: 0xB3C6A0, dark: UIColor(hex: 0x445340)))
        }
    }
}

// MARK: - Detail sheet

struct MilestoneDetail: View {
    let milestone: Milestone
    @Environment(ProgressStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let category = milestone.category
        let achieved = store.isAchieved(milestone)

        NavigationStack {
            VStack(spacing: 18) {
                Label(category.title, systemImage: category.symbol)
                    .font(.brand(.subheadline, .bold))
                    .foregroundStyle(category.shade)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(category.color.opacity(0.18)))

                Text("By \(milestone.ageLabel.lowercased()), most children…")
                    .font(.brand(.subheadline, .semibold))
                    .foregroundStyle(Color.muted)

                BalancedLayout {
                    Text(milestone.text)
                        .font(.brand(.title2, .bold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // 2 × 2: Theory, Practice / Wear, Play
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 10) {
                    ForEach(IdeaKind.allCases) { kind in
                        if let shopEdit = kind.shopEdit {
                            // Play and Wear open this milestone's products in the Shop tab.
                            Button {
                                router.openShop(for: milestone, edit: shopEdit)  // also closes this card
                            } label: {
                                IdeaLabel(kind: kind)
                            }
                            .buttonStyle(ideaStyle)
                        } else {
                            // Theory and Practice open inside the card.
                            NavigationLink {
                                IdeaView(kind: kind, milestone: milestone)
                            } label: {
                                IdeaLabel(kind: kind)
                            }
                            .buttonStyle(ideaStyle)
                        }
                    }
                }
                .padding(.top, 4)

                Spacer(minLength: 0)

                if achieved {
                    Label("Reached!", systemImage: "checkmark.seal.fill")
                        .font(.brand(.headline, .semibold))
                        .foregroundStyle(reachedShade)
                }

                Button(achieved ? "Not yet" : "My child can do this!") {
                    store.toggle(milestone)
                    dismiss()
                }
                .buttonStyle(
                    achieved
                        ? ChunkyButtonStyle(face: Color.cardBackground, edge: Color.edgeGray, foreground: Color.muted)
                        : ChunkyButtonStyle(face: category.color, edge: category.shade)
                )
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 16)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var ideaStyle: ChunkyButtonStyle {
        ChunkyButtonStyle(face: Color.cardBackground, edge: Color.edgeGray, foreground: milestone.category.shade, compact: true)
    }
}

struct IdeaLabel: View {
    let kind: IdeaKind

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: kind.symbol)
                .font(.system(size: 22, weight: .bold))
                .frame(height: 28)  // same height for every icon, so labels line up
            Text(kind.title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}

// MARK: - Theory / Practice / Wear / Play

/// The four buttons on a milestone card, in display order.
enum IdeaKind: String, CaseIterable, Identifiable {
    /// Why this milestone matters (guides.json "theory").
    case theory
    /// What parents can do around this skill (guides.json "practice").
    case practice
    /// Clothes for the milestone (Shop tab).
    case wear
    /// Toys and gear (Shop tab).
    case play

    var id: String { rawValue }

    var title: String {
        switch self {
        case .theory: "Theory"
        case .play: ShopEdit.play.title
        case .wear: ShopEdit.outfit.title
        case .practice: "Practice"
        }
    }

    var symbol: String {
        switch self {
        case .theory: "book.fill"
        case .play: ShopEdit.play.symbol
        case .wear: ShopEdit.outfit.symbol
        case .practice: "figure.2.and.child.holdinghands"
        }
    }

    /// The Shop edit this button opens; nil for the ones that open in the card.
    var shopEdit: ShopEdit? {
        switch self {
        case .play: .play
        case .wear: .outfit
        case .theory, .practice: nil
        }
    }

    var placeholder: String {
        switch self {
        case .theory: "Why this milestone matters, and what it builds toward, will appear here."
        case .practice: "Simple ways to talk, play and bond with your child around this skill will appear here."
        case .play, .wear: ""
        }
    }
}

/// Theory and Practice text per milestone (guides.json, from scripts/make_guides.py).
enum GuideData {
    struct Entry: Codable {
        let theory: [String]
        let practice: [String]
    }

    static let byMilestone: [String: Entry] = {
        guard let url = Bundle.main.url(forResource: "guides", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let map = try? JSONDecoder().decode([String: Entry].self, from: data)
        else {
            assertionFailure("guides.json missing or invalid")
            return [:]
        }
        return map
    }()

    /// nil when this milestone has no text yet (the button shows a coming-soon note).
    static func paragraphs(for milestone: Milestone, _ kind: IdeaKind) -> [String]? {
        guard let entry = byMilestone[milestone.id] else { return nil }
        switch kind {
        case .theory: return entry.theory
        case .practice: return entry.practice
        case .play, .wear: return nil
        }
    }
}

struct IdeaView: View {
    let kind: IdeaKind
    let milestone: Milestone

    var body: some View {
        let category = milestone.category
        VStack(spacing: 0) {
            BalancedLayout {
                Text(milestone.text)
                    .font(.brand(.headline, .semibold))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(Color.muted)
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            if let paragraphs = GuideData.paragraphs(for: milestone, kind), !paragraphs.isEmpty {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, text in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: kind.symbol)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 32, height: 32)
                                    .background(Circle().fill(category.color))
                                Text(text)
                                    .font(.brand(.body, .medium))
                                    .foregroundStyle(Color.ink)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 18).fill(Color.cardBackground))
                        }
                    }
                    .padding(16)
                }
            } else {
                ComingSoonView(
                    symbol: kind.symbol,
                    color: category.color,
                    edge: category.shade,
                    message: kind.placeholder
                )
            }
        }
        .background(Color.appBackground)
        .navigationTitle(kind.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    JourneyView()
        .environment(ProgressStore())
        .environment(AppRouter())
}
