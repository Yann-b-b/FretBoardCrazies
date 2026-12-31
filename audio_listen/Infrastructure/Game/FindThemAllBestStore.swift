import Foundation

struct FindThemAllBestStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func best(for noteName: NoteName, instrument: Instrument, frets: ClosedRange<Int>) -> TimeInterval? {
        let seconds = defaults.double(forKey: key(for: noteName, instrument: instrument, frets: frets))
        return seconds > 0 ? seconds : nil
    }

    func record(_ seconds: TimeInterval, for noteName: NoteName, instrument: Instrument, frets: ClosedRange<Int>) {
        if let best = best(for: noteName, instrument: instrument, frets: frets), best <= seconds { return }
        defaults.set(seconds, forKey: key(for: noteName, instrument: instrument, frets: frets))
    }

    private func key(for noteName: NoteName, instrument: Instrument, frets: ClosedRange<Int>) -> String {
        "\(GameSettingsKeys.findThemAllBestPrefix).\(instrument.id).\(frets.lowerBound)-\(frets.upperBound).\(noteName.rawValue)"
    }
}
