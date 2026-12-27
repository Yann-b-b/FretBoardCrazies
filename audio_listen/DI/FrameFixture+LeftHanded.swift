#if DEBUG
import Foundation

extension FrameFixture {
    func seedHandedness() {
        HandednessStore().save(leftHanded ? .left : .right)
    }
}
#endif
