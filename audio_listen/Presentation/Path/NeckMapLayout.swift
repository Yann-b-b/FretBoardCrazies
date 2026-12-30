import CoreGraphics

struct NeckMapLayout {
    static let lastFret = PathNeck.lastFret
    static let bossColumns = 3
    static let bossTabWidth: CGFloat = 46
    static let bossTabHeight: CGFloat = 24
    static let bossTabGap: CGFloat = 4
    static let bossHeadingHeight: CGFloat = 16
    static let bossesWidth = CGFloat(bossColumns) * bossTabWidth + CGFloat(bossColumns - 1) * bossTabGap
    static let sectionGap: CGFloat = 10

    struct Cell: Identifiable, Equatable {
        let position: FretPosition
        let item: DrillItemKey
        let stageIndex: Int

        var id: FretPosition { position }
    }

    let stages: [PathStage]
    let cells: [Cell]
    let geometry: FretboardGeometry

    init(instrument: Instrument, stages: [PathStage], handedness: Handedness, size: CGSize) {
        let regions = stages.filter { $0.kind == .region }
        var introducingStage: [FretPosition: Int] = [:]
        for stage in regions {
            for position in stage.positions where introducingStage[position] == nil {
                introducingStage[position] = stage.index
            }
        }
        var teachingStage: [DrillItemKey: Int] = [:]
        for stage in regions {
            for item in stage.items where teachingStage[item] == nil {
                teachingStage[item] = stage.index
            }
        }
        self.stages = stages
        cells = (1...max(instrument.stringCount, 1)).flatMap { string in
            (0...Self.lastFret).compactMap { fret -> Cell? in
                guard let name = instrument.note(at: string, fret: fret)?.name else { return nil }
                let position = FretPosition(string: string, fret: fret)
                let item = DrillItemKey(noteName: name, string: string)
                guard let stageIndex = introducingStage[position] ?? teachingStage[item] else { return nil }
                return Cell(position: position, item: item, stageIndex: stageIndex)
            }
        }
        geometry = FretboardGeometry(
            size: CGSize(width: max(size.width - Self.bossesWidth - Self.sectionGap, 0), height: size.height),
            stringCount: instrument.stringCount,
            fretCount: Self.lastFret,
            handedness: handedness
        )
    }

    var boardSize: CGSize { geometry.size }
    var rowHeight: CGFloat { geometry.stringY(1) }
    var cellWidth: CGFloat { boardSize.width / CGFloat(Self.lastFret + 1) }
    var bosses: [PathStage] { stages.filter { $0.kind == .boss } }

    func cells(of stage: PathStage) -> [Cell] {
        let held = Set(stage.positions)
        return cells.filter { held.contains($0.position) }
    }

    func anchor(of stage: PathStage) -> Cell? {
        guard stage.kind == .region else { return nil }
        return cells.first { $0.stageIndex == stage.index } ?? cells(of: stage).first
    }

    func frame(of cell: Cell) -> CGRect {
        let centre = geometry.point(string: cell.position.string, fret: cell.position.fret)
        return CGRect(x: centre.x - cellWidth / 2, y: centre.y - rowHeight / 2, width: cellWidth, height: rowHeight)
    }

    func outlines(of stage: PathStage) -> [CGRect] {
        let fretsByString = Dictionary(grouping: cells(of: stage), by: \.position.string).mapValues { $0.map(\.position.fret).sorted() }
        var finished: [CGRect] = []
        var growing: [(frets: ClosedRange<Int>, rect: CGRect)] = []
        for string in fretsByString.keys.sorted() {
            let runs = Self.runs(of: fretsByString[string] ?? [])
            var stillGrowing: [(frets: ClosedRange<Int>, rect: CGRect)] = []
            for run in runs {
                let rect = frame(ofRun: run, onString: string)
                if let above = growing.first(where: { $0.frets == run && abs($0.rect.maxY - rect.minY) < 0.5 }) {
                    stillGrowing.append((run, above.rect.union(rect)))
                } else {
                    stillGrowing.append((run, rect))
                }
            }
            finished += growing.filter { earlier in !stillGrowing.contains { $0.rect.contains(earlier.rect) } }.map(\.rect)
            growing = stillGrowing
        }
        return finished + growing.map(\.rect)
    }

    private func frame(ofRun run: ClosedRange<Int>, onString string: Int) -> CGRect {
        let first = geometry.point(string: string, fret: run.lowerBound)
        let last = geometry.point(string: string, fret: run.upperBound)
        let left = min(first.x, last.x) - cellWidth / 2
        return CGRect(x: left, y: first.y - rowHeight / 2, width: abs(last.x - first.x) + cellWidth, height: rowHeight)
    }

    private static func runs(of sortedFrets: [Int]) -> [ClosedRange<Int>] {
        var runs: [ClosedRange<Int>] = []
        for fret in sortedFrets {
            if let last = runs.last, fret == last.upperBound + 1 {
                runs[runs.count - 1] = last.lowerBound...fret
            } else if runs.last?.contains(fret) != true {
                runs.append(fret...fret)
            }
        }
        return runs
    }
}
