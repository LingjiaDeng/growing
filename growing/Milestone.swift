import SwiftUI

enum MilestoneCategory: String, CaseIterable, Identifiable, Codable {
    case social, language, cognitive, movement

    var id: String { rawValue }

    var title: String {
        switch self {
        case .social: "Social & Emotional"
        case .language: "Language & Communication"
        case .cognitive: "Cognitive"
        case .movement: "Movement & Physical"
        }
    }

    var shortTitle: String {
        switch self {
        case .social: "Social"
        case .language: "Language"
        case .cognitive: "Thinking"
        case .movement: "Movement"
        }
    }

    var symbol: String {
        switch self {
        case .social: "heart.fill"
        case .language: "bubble.left.and.bubble.right.fill"
        case .cognitive: "lightbulb.fill"
        case .movement: "figure.walk"
        }
    }

    /// Category colors from the growingivy.xyz milestones page.
    var color: Color {
        switch self {
        case .social: Color(hex: 0x6F8CA6)
        case .language: Color(hex: 0xC08472)
        case .cognitive: Color(hex: 0x7F9C86)
        case .movement: Color(hex: 0xC4A467)
        }
    }

    /// Darker "edge" underneath, for the raised 3D look.
    var shade: Color { color.darker() }
}

struct Milestone: Identifiable, Codable, Hashable {
    let id: String
    let ageMonths: Int
    let category: MilestoneCategory
    let text: String

    var ageLabel: String { Milestone.ageLabel(ageMonths) }

    static func ageLabel(_ months: Int) -> String {
        if months >= 12 && months % 12 == 0 {
            let years = months / 12
            return years == 1 ? "1 Year" : "\(years) Years"
        }
        return "\(months) Months"
    }
}

struct AgeSection: Identifiable {
    let ageMonths: Int
    let milestones: [Milestone]
    var id: Int { ageMonths }
    var title: String { Milestone.ageLabel(ageMonths) }
}

enum MilestoneData {
    /// All CDC milestones, in CSV order (by age, then category).
    static let all: [Milestone] = {
        guard let url = Bundle.main.url(forResource: "milestones", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Milestone].self, from: data)
        else {
            assertionFailure("milestones.json missing or invalid")
            return []
        }
        return list
    }()

    static func milestones(in category: MilestoneCategory) -> [Milestone] {
        all.filter { $0.category == category }
    }

    static func sections(for category: MilestoneCategory) -> [AgeSection] {
        let grouped = Dictionary(grouping: milestones(in: category), by: \.ageMonths)
        return grouped.keys.sorted().map { AgeSection(ageMonths: $0, milestones: grouped[$0]!) }
    }
}
