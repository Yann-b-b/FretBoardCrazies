//
//  GameSettingsKeys.swift
//  audio_listen
//
//  Shared UserDefaults keys for game-related settings (single source of truth).
//

import Foundation

enum GameSettingsKeys {
    static let fretRange = "fretRange"
    static let countdownEnabled = "countdownEnabled"
    static let touchMode = "touchMode"
    static let lastOpenTab = "lastOpenTab"
    static let leftHanded = "leftHanded"
    static let practiceReminder = "practiceReminder"
    static let sprintBestByMediumPrefix = "sprintBestIn"
    static let sprintMedium = "sprintMedium"
    static let seenPathLessons = "seenPathLessons"
    static let pathMapStyle = "pathMapStyle"
    static let handsFree = "handsFree"
    static let speechRate = "speechRate"
    static let playNotesOnTap = "playNotesOnTap"
    static let spaceMode = "spaceMode"
    static let drillMode = "drillMode"
    static let bonusStarsPrefix = "bonusStars"
    static let earBonusMode = "earBonusMode"
    static let intervalWheelShown = "intervalWheelShown"
    static let earProgressPrefix = "audio_listen_ear_progress"
    static let answersBySpeaking = "answersBySpeaking"
}
