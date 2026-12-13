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

    private var hue: Double {
        switch self {
        case .social: 0.99
        case .language: 0.57
        case .cognitive: 0.74
        case .movement: 0.36
        }
    }

    /// Top face of buttons and banners.
    var color: Color { Color(hue: hue, saturation: 0.50, brightness: 0.84) }
    /// Darker "edge" underneath, for the raised 3D look.
    var shade: Color { Color(hue: hue, saturation: 0.58, brightness: 0.64) }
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
