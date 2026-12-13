import SwiftUI

// MARK: - Shop

struct ShopView: View {
    var body: some View {
        NavigationStack {
            ComingSoonView(
                symbol: "bag.fill",
                color: MilestoneCategory.language.color,
                edge: MilestoneCategory.language.shade,
                message: "Toys and gear picked for each milestone, so you can support what your child is learning right now."
            )
            .navigationTitle("Shop")
        }
    }
}

// MARK: - Saved

struct SavedView: View {
    var body: some View {
        NavigationStack {
            ComingSoonView(
                symbol: "bookmark.fill",
                color: MilestoneCategory.cognitive.color,
                edge: MilestoneCategory.cognitive.shade,
                message: "Products and milestones you save will show up here."
            )
            .navigationTitle("Saved")
        }
    }
}

// MARK: - Profile

struct ProfileView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        NavigationStack {
            List {
                Section {
                    let total = MilestoneData.all.count
                    let done = store.count(in: MilestoneData.all)
                    HStack(spacing: 14) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 52, height: 52)
                            .background(Circle().fill(gold))
                            .background(Circle().fill(goldShade).offset(y: 4))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(done) milestones reached")
                                .font(.headline)
                            Text("out of \(total), from 2 months to 5 years")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.vertical, 6)
                }

                Section("Progress by category") {
                    ForEach(MilestoneCategory.allCases) { category in
                        let all = MilestoneData.milestones(in: category)
                        let done = store.count(in: all)
                        HStack(spacing: 12) {
                            Image(systemName: category.symbol)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 34, height: 34)
                                .background(RoundedRectangle(cornerRadius: 9).fill(category.color))
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(category.title)
                                        .font(.subheadline.weight(.semibold))
                                    Spacer()
                                    Text("\(done)/\(all.count)")
                                        .font(.subheadline.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                                ProgressView(value: Double(done), total: Double(max(all.count, 1)))
                                    .tint(category.color)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                Section("About") {
                    Text("Milestones come from the CDC's “Learn the Signs. Act Early.” program. Every child grows at their own pace. Talk to your pediatrician if you have concerns.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Profile")
        }
    }
}

// MARK: - Shared placeholder

struct ComingSoonView: View {
    let symbol: String
    let color: Color
    let edge: Color
    let message: String

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: symbol)
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 100, height: 100)
                .background(Circle().fill(color))
                .background(Circle().fill(edge).offset(y: 7))
                .padding(.bottom, 8)
            Text("Coming soon")
                .font(.title2.weight(.heavy))
            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
    }
}

#Preview("Profile") {
    ProfileView()
        .environment(ProgressStore())
}
