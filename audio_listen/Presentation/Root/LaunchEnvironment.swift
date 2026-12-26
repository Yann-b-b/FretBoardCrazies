import SwiftUI

extension EnvironmentValues {
    @Entry var ambientMotionEnabled = true
    @Entry var soundEffectsEnabled = true
    @Entry var clock: Clock = SystemClock()
    @Entry var scrollRestGrid: Double?
}
