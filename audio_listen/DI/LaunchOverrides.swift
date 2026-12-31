import Foundation

struct LaunchOverrides {
    var clock: Clock = SystemClock()
    var scheduler: DrillScheduler = TimerDrillScheduler()
    var startingCombo = 0
    var startingComboOfLaterRuns: Int?
    var startingFastAnswers = 0
    var startingSprintRun: SprintRun?
    var startingTab: AppTab?
    var showsTouches = false
    var randomUnit: () -> Double = { Double.random(in: 0..<1) }
    var nameNoteProbability: Double?
    var ambientMotionEnabled = true
    var soundEffectsEnabled = true
    var questsForDay: (Date) -> [Quest] = { QuestCatalogue.dailyQuests(on: $0, calendar: .current) }
    var homeIndicatorHidden = false
    var scrollRestGrid: Double?
    var microphonePermission: MicrophonePermissionRequesting = SystemMicrophonePermission()
    var reminderScheduler: PracticeReminderScheduling = LocalNotificationReminder(clock: SystemClock(), calendar: .current)
    var makePitchDetector: () -> PitchDetectorProtocol = {
        DebouncedPitchDetector(wrapping: AudioKitPitchAdapter(), stabilityDuration: 0.10)
    }

    var questionSoundSession: QuestionSoundSession = SystemQuestionSoundSession()
    var makeSpokenNoteListener: (MicrophonePermissionRequesting) -> SpokenNoteListening = { microphonePermission in
        SpeechNoteListener(microphonePermission: microphonePermission, notationStyle: { NotationStyleStore().load() })
    }

    static var current: LaunchOverrides {
        #if DEBUG
        FrameFixture.current?.overrides ?? LaunchOverrides()
        #else
        LaunchOverrides()
        #endif
    }
}
