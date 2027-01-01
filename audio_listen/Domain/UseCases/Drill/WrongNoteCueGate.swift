import Foundation

struct WrongNoteCueGate {
    static let secondsOfSilenceBeforeTheSameNoteCountsAgain: TimeInterval = 1

    private var lastNoteHeard: Note?
    private var lastHeardAt: Date?

    mutating func heardRightNote(_ note: Note, at now: Date) {
        remember(note, at: now)
    }

    mutating func listeningResumed(at now: Date) {
        guard lastNoteHeard != nil else { return }
        lastHeardAt = now
    }

    mutating func wrongNoteDeservesCue(_ note: Note, at now: Date) -> Bool {
        let isStillTheSameNoteRinging = note == lastNoteHeard && lastHeardAt.map {
            now.timeIntervalSince($0) < Self.secondsOfSilenceBeforeTheSameNoteCountsAgain
        } == true
        remember(note, at: now)
        return !isStillTheSameNoteRinging
    }

    private mutating func remember(_ note: Note, at now: Date) {
        lastNoteHeard = note
        lastHeardAt = now
    }
}
