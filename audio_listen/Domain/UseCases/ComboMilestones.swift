enum ComboMilestones {
    static let firstMilestone = 5
    static let all = [firstMilestone] + SpaceDepth.comboAtEachStep

    static func isMilestone(_ combo: Int) -> Bool {
        all.contains(combo)
    }
}
