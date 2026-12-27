import Foundation

struct SprintBestStore: SprintBestKeeping {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    static func userDefaultsKey(forStage stageID: Int, instrument: Instrument) -> String {
        "\(GameSettingsKeys.sprintBestPrefix).\(instrument.id).\(stageID)"
    }

    func best(forStage stageID: Int, instrument: Instrument) -> Int {
        defaults.integer(forKey: Self.userDefaultsKey(forStage: stageID, instrument: instrument))
    }

    func record(score: Int, forStage stageID: Int, instrument: Instrument) -> Bool {
        guard score > best(forStage: stageID, instrument: instrument) else { return false }
        defaults.set(score, forKey: Self.userDefaultsKey(forStage: stageID, instrument: instrument))
        return true
    }
}
