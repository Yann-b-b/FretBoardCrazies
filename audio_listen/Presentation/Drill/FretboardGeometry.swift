import CoreGraphics

struct FretboardGeometry {
    let size: CGSize
    let stringCount: Int
    let fretCount: Int
    let handedness: Handedness

    init(size: CGSize, stringCount: Int = 6, fretCount: Int = 12, handedness: Handedness = .right) {
        self.size = size
        self.stringCount = stringCount
        self.fretCount = fretCount
        self.handedness = handedness
    }

    func stringY(_ string: Int) -> CGFloat {
        let inset = size.height / CGFloat(stringCount + 1)
        return inset * CGFloat(string)
    }

    var inlayCentreY: CGFloat {
        let upperMiddleString = stringCount / 2
        return (stringY(upperMiddleString) + stringY(upperMiddleString + 1)) / 2
    }

    var octaveInlayYs: [CGFloat] {
        let stringSpacing = stringY(1)
        return [inlayCentreY - stringSpacing, inlayCentreY + stringSpacing]
    }

    var headEdgeX: CGFloat { mirroredWhenLeftHanded(0) }
    var bodyEdgeX: CGFloat { mirroredWhenLeftHanded(size.width) }

    func fretWireX(_ fret: Int) -> CGFloat {
        mirroredWhenLeftHanded(cellWidth * CGFloat(fret + 1))
    }

    func stringStartX(startFret: Int) -> CGFloat {
        mirroredWhenLeftHanded(cellWidth * CGFloat(startFret))
    }

    func point(string: Int, fret: Int) -> CGPoint {
        CGPoint(x: mirroredWhenLeftHanded(cellWidth * (CGFloat(fret) + 0.5)), y: stringY(string))
    }

    func hitTest(point: CGPoint) -> FretPosition? {
        let inset = size.height / CGFloat(stringCount + 1)
        guard inset > 0, cellWidth > 0 else { return nil }
        let string = Int((point.y / inset).rounded())
        let fret = Int((mirroredWhenLeftHanded(point.x) / cellWidth).rounded(.down))
        guard string >= 1, string <= stringCount, fret >= 0, fret <= fretCount else { return nil }
        return FretPosition(string: string, fret: fret)
    }

    private var cellWidth: CGFloat { size.width / CGFloat(fretCount + 1) }

    private func mirroredWhenLeftHanded(_ rightHandedX: CGFloat) -> CGFloat {
        switch handedness {
        case .right: rightHandedX
        case .left: size.width - rightHandedX
        }
    }
}
