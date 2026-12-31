import SwiftUI

struct DrillLayoutMetrics {
    let compact: Bool

    init(verticalSizeClass: UserInterfaceSizeClass?) {
        compact = verticalSizeClass == .compact
    }

    var fretboardMinHeight: CGFloat { compact ? 120 : 220 }
    var fretboardMaxHeight: CGFloat { compact ? .infinity : 320 }
    var promptHeight: CGFloat { compact ? 44 : 72 }
    var promptNoteSize: CGFloat { compact ? 40 : 64 }
}
