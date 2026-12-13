import Foundation
import Observation

/// Remembers which milestones the child has reached, saved on the device.
@Observable
final class ProgressStore {
    private(set) var achieved: Set<String>
    private let key = "achievedMilestones"

    init() {
        achieved = Set(UserDefaults.standard.stringArray(forKey: key) ?? [])
    }

    func isAchieved(_ milestone: Milestone) -> Bool {
        achieved.contains(milestone.id)
    }

    func toggle(_ milestone: Milestone) {
        if achieved.contains(milestone.id) {
            achieved.remove(milestone.id)
        } else {
            achieved.insert(milestone.id)
        }
        UserDefaults.standard.set(Array(achieved), forKey: key)
    }

    func count(in milestones: [Milestone]) -> Int {
        milestones.filter(isAchieved).count
    }
}
