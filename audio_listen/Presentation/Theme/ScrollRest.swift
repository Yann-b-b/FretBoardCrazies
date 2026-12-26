import SwiftUI

struct RestsOnGrid: ScrollTargetBehavior {
    let grid: Double

    func updateTarget(_ target: inout ScrollTarget, context: TargetContext) {
        let endOfPage = context.contentSize.height - context.containerSize.height
        let nearestGridLine = (target.rect.origin.y / grid).rounded() * grid
        target.rect.origin.y = min(nearestGridLine, max(endOfPage, 0))
    }
}

private struct ScrollRestingOnLaunchGrid: ViewModifier {
    @Environment(\.scrollRestGrid) private var grid

    func body(content: Content) -> some View {
        if let grid {
            content.scrollTargetBehavior(RestsOnGrid(grid: grid))
        } else {
            content
        }
    }
}

extension View {
    func scrollRestingOnLaunchGrid() -> some View {
        modifier(ScrollRestingOnLaunchGrid())
    }
}
