import Foundation

struct AchievementProgressStore {
    static func userDefaultsKey(for instrument: Instrument, mode: InputMode) -> String {
        "audio_listen_achievements.\(instrument.id).\(mode.storageName)"
    }

    private let defaults: UserDefaults
    private let calendar: Calendar

    init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar
    }

    func load(for instrument: Instrument, mode: InputMode) -> AchievementProgress {
        guard let data = defaults.data(forKey: Self.userDefaultsKey(for: instrument, mode: mode)),
              let progress = try? JSONDecoder().decode(AchievementProgress.self, from: data) else {
            return .none
        }
        return progress
    }

    func save(_ progress: AchievementProgress, for instrument: Instrument, mode: InputMode) {
        guard let data = try? JSONEncoder().encode(progress) else { return }
        defaults.set(data, forKey: Self.userDefaultsKey(for: instrument, mode: mode))
    }

    func recordCorrect(for instrument: Instrument, mode: InputMode, streak: Int, now: Date) {
        let updated = load(for: instrument, mode: mode).recordingCorrect(streak: streak, now: now, calendar: calendar)
        save(updated, for: instrument, mode: mode)
    }
}

private extension InputMode {
    var storageName: String {
        switch self {
        case .instrument: "instrument"
        case .tapping: "tapping"
        }
    }
}
