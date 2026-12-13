import SwiftUI

struct ContentView: View {
    @Environment(ProgressStore.self) private var store
    @State private var category: MilestoneCategory = .social
    @State private var selected: Milestone?

    private var sections: [AgeSection] { MilestoneData.sections(for: category) }

    /// First milestone in this category the child hasn't reached yet.
    private var nextMilestone: Milestone? {
        MilestoneData.milestones(in: category).first { !store.isAchieved($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            CategoryBar(selection: $category)
            Divider()
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 28) {
                        ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                            AgeSectionView(
                                section: section,
                                category: category,
                                startIndex: startIndex(of: index),
                                nextID: nextMilestone?.id,
                                onTap: { selected = $0 }
                            )
                        }
                        Text("Milestones from the CDC's “Learn the Signs. Act Early.” program. Every child grows at their own pace. Talk to your pediatrician if you have concerns.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .padding(.top, 8)
                    }
                    .padding(.vertical, 20)
                }
                .onAppear { scrollToNext(proxy, animated: false) }
                .onChange(of: category) { scrollToNext(proxy, animated: true) }
            }
        }
        .background(Color(.systemBackground))
        .sheet(item: $selected) { milestone in
            MilestoneDetail(milestone: milestone)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sensoryFeedback(.success, trigger: store.achieved.count)
    }

    /// Running index across sections, so the zig-zag path flows continuously.
    private func startIndex(of sectionIndex: Int) -> Int {
        sections.prefix(sectionIndex).reduce(0) { $0 + $1.milestones.count + 1 }
    }

    private func scrollToNext(_ proxy: ScrollViewProxy, animated: Bool) {
        guard let id = nextMilestone?.id else { return }
        if animated {
            withAnimation { proxy.scrollTo(id, anchor: .center) }
        } else {
            proxy.scrollTo(id, anchor: .center)
        }
    }
}

// MARK: - Category switcher

struct CategoryBar: View {
    @Binding var selection: MilestoneCategory
    @Environment(ProgressStore.self) private var store

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                ForEach(MilestoneCategory.allCases) { category in
                    let isSelected = category == selection
                    Button {
                        selection = category
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: category.symbol)
                                .font(.system(size: 20, weight: .bold))
                            Text(category.shortTitle)
                                .font(.caption2.weight(.heavy))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        .foregroundStyle(isSelected ? .white : category.shade)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isSelected ? category.color : Color(.secondarySystemBackground))
                        )
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(isSelected ? category.shade : Color(.systemGray4))
                                .offset(y: 4)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }

            let all = MilestoneData.milestones(in: selection)
            let done = store.count(in: all)
            HStack(spacing: 10) {
                Text(selection.title)
                    .font(.subheadline.weight(.bold))
                Spacer()
                ProgressView(value: Double(done), total: Double(max(all.count, 1)))
                    .tint(selection.color)
                    .frame(width: 90)
                Text("\(done)/\(all.count)")
                    .font(.subheadline.weight(.bold).monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .animation(.snappy, value: selection)
    }
}

// MARK: - One age band on the path

struct AgeSectionView: View {
    let section: AgeSection
    let category: MilestoneCategory
    let startIndex: Int
    let nextID: String?
    let onTap: (Milestone) -> Void
    @Environment(ProgressStore.self) private var store

    var body: some View {
        let done = store.count(in: section.milestones)
        let complete = done == section.milestones.count

        VStack(spacing: 22) {
            SectionBanner(title: section.title, category: category,
                          done: done, total: section.milestones.count)
                .padding(.bottom, 30)

            ForEach(Array(section.milestones.enumerated()), id: \.element.id) { i, milestone in
                let achieved = store.isAchieved(milestone)
                Button {
                    onTap(milestone)
                } label: {
                    Image(systemName: achieved ? "checkmark" : category.symbol)
                        .font(.system(size: 28, weight: .heavy))
                        .foregroundStyle(.white)
                }
                .buttonStyle(CoinButtonStyle(
                    face: achieved ? gold : category.color,
                    edge: achieved ? goldShade : category.shade
                ))
                .overlay(alignment: .top) {
                    if milestone.id == nextID {
                        NextBubble(color: category.shade)
                            .fixedSize()
                            .offset(y: -42)
                    }
                }
                .zIndex(milestone.id == nextID ? 1 : 0)
                .accessibilityLabel(milestone.text)
                .accessibilityValue(achieved ? "Reached" : "Not yet")
                .offset(x: zigzag(startIndex + i))
                .id(milestone.id)
            }

            // Trophy at the end of each age band, lights up when all are reached.
            Image(systemName: "trophy.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(complete ? goldShade : Color(.systemGray3))
                .frame(width: 70, height: 70)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(complete ? gold.opacity(0.25) : Color(.secondarySystemBackground))
                )
                .scaleEffect(complete ? 1.08 : 1)
                .animation(.spring(duration: 0.4, bounce: 0.5), value: complete)
                .offset(x: zigzag(startIndex + section.milestones.count))
                .accessibilityLabel(complete ? "All \(section.title) milestones reached" : "\(section.title) reward, locked")
        }
    }

    /// Gentle S-curve so the nodes wind down the screen.
    private func zigzag(_ index: Int) -> CGFloat {
        CGFloat(sin(Double(index) * .pi / 4)) * 70
    }
}

struct SectionBanner: View {
    let title: String
    let category: MilestoneCategory
    let done: Int
    let total: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("BY AGE")
                    .font(.caption.weight(.heavy))
                    .opacity(0.8)
                Text(title)
                    .font(.title2.weight(.heavy))
            }
            Spacer()
            Label("\(done)/\(total)", systemImage: done == total ? "checkmark.seal.fill" : "star.fill")
                .font(.headline.weight(.heavy).monospacedDigit())
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(RoundedRectangle(cornerRadius: 16).fill(category.color))
        .background(RoundedRectangle(cornerRadius: 16).fill(category.shade).offset(y: 5))
        .padding(.horizontal, 16)
    }
}

// MARK: - Detail sheet

struct MilestoneDetail: View {
    let milestone: Milestone
    @Environment(ProgressStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let category = milestone.category
        let achieved = store.isAchieved(milestone)

        VStack(spacing: 18) {
            Label(category.title, systemImage: category.symbol)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(category.shade)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(category.color.opacity(0.18)))

            Text("By \(milestone.ageLabel.lowercased()), most children…")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            Text(milestone.text)
                .font(.title2.weight(.bold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)

            if achieved {
                Label("Reached!", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .foregroundStyle(goldShade)
            }

            Button(achieved ? "Not yet" : "My child can do this!") {
                store.toggle(milestone)
                dismiss()
            }
            .buttonStyle(
                achieved
                    ? ChunkyButtonStyle(face: Color(.secondarySystemBackground), edge: Color(.systemGray4), foreground: .secondary)
                    : ChunkyButtonStyle(face: category.color, edge: category.shade)
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 16)
    }
}

#Preview {
    ContentView()
        .environment(ProgressStore())
}
