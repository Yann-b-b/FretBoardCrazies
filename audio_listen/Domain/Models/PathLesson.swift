import Foundation

struct PathLesson: Identifiable, Equatable {
    let id: String
    let title: String
    let body: String
}

enum PathLessons {
    static let readingAPrompt = PathLesson(
        id: "reading-a-prompt",
        title: "Reading a prompt",
        body: "A prompt names a note and a string. Find that note on that string, then tap it or play it."
    )
    static let stringsAndFrets = PathLesson(
        id: "strings-and-frets",
        title: "Strings and frets",
        body: "Each string is named after the note it plays open. Every fret towards the body raises the note by one half step."
    )
    static let sprint = PathLesson(
        id: "sprint",
        title: "The sprint",
        body: "A sprint is one minute on a stage's notes, and a miss costs only time. Score \(SprintRun.target) and the stage is passed, even a locked one."
    )
    static let handsFree = PathLesson(
        id: "hands-free",
        title: "Hands-free",
        body: "With the microphone on, hands-free practice speaks each prompt and listens for your answer. You can play without looking at the screen."
    )
    static let boss = PathLesson(
        id: "boss",
        title: "The boss",
        body: "A boss holds every note of the stages before it. It is passed like any other stage, over more notes."
    )
    static let sharps = PathLesson(
        id: "sharps",
        title: "Sharps",
        body: "A sharp sits one fret above its natural note: F sharp is one fret above F. Sharps fill the frets between the natural notes."
    )

    static let forTheOpeningRegions = [readingAPrompt, stringsAndFrets, sprint, handsFree]
    static let all = forTheOpeningRegions + [boss, sharps]

    static func lesson(withID id: String) -> PathLesson? {
        all.first { $0.id == id }
    }
}
