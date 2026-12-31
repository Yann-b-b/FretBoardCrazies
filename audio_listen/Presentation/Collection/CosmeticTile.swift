import SwiftUI

enum CosmeticTileState: Equatable {
    case inUse
    case ready
    case locked(String)
    case needsStars(needed: Int, earned: Int)
    case needsBonusStars(needed: Int, earned: Int)
    case needsPro

    var isLocked: Bool {
        switch self {
        case .inUse, .ready: false
        case .locked, .needsStars, .needsBonusStars, .needsPro: true
        }
    }

    init(cosmetic: Cosmetic, selection: StyleSelection, access: CollectionAccess) {
        if access.isUnlocked(cosmetic) {
            self = selection.active(cosmetic.slot, access: access) == cosmetic ? .inUse : .ready
            return
        }
        switch cosmetic.unlock {
        case .always: self = .ready
        case .trophy(let id): self = .locked(Achievements.all.first { $0.id == id }?.title ?? "Trophy")
        case .belt(let belt): self = .locked("\(belt.displayName) belt")
        case .gift(let number): self = .locked("Gift \(number)")
        case .farGoal(let id): self = .locked(FarGoals.goal(withID: id)?.title ?? "Far goal")
        case .stars(let needed): self = .needsStars(needed: needed, earned: access.pathStars)
        case .bonusStars(let needed): self = .needsBonusStars(needed: needed, earned: access.bonusStars)
        case .pro: self = .needsPro
        }
    }
}

struct CosmeticTile: View {
    let cosmetic: Cosmetic
    let state: CosmeticTileState
    let isNew: Bool

    private static let previewHeight: CGFloat = 40
    private static let lockedPreviewOpacity = 0.45
    private static let selectedBorder: CGFloat = 3
    private static let statusLines = 2

    var body: some View {
        VStack(spacing: Spacing.hairline) {
            CosmeticPreview(cosmetic: cosmetic)
                .frame(height: Self.previewHeight)
                .opacity(state.isLocked ? Self.lockedPreviewOpacity : 1)
            Text(cosmetic.title)
                .font(Typeface.caption)
                .foregroundStyle(state.isLocked ? Palette.inkSoft : Palette.ink)
                .lineLimit(1)
            statusLine
                .font(Typeface.eyebrow)
                .lineLimit(Self.statusLines, reservesSpace: true)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.small)
        .frame(maxWidth: .infinity)
        .paperPanel(cornerRadius: Spacing.large)
        .overlay {
            if state == .inUse {
                RoundedRectangle(cornerRadius: Spacing.large)
                    .strokeBorder(Palette.accent, lineWidth: Self.selectedBorder)
            }
        }
        .overlay(alignment: .topLeading) {
            if state.isLocked {
                Image(systemName: "lock.fill")
                    .font(Typeface.eyebrow)
                    .foregroundStyle(Palette.inkSoft)
                    .padding(Spacing.small)
            }
        }
        .overlay(alignment: .topTrailing) {
            if isNew {
                Text("New")
                    .font(Typeface.eyebrow)
                    .foregroundStyle(Palette.onAccent)
                    .padding(.horizontal, Spacing.small)
                    .padding(.vertical, Spacing.hairline)
                    .background(Palette.accent, in: .capsule)
                    .offset(x: Spacing.xSmall, y: -Spacing.xSmall)
            }
        }
        .contentShape(.rect(cornerRadius: Spacing.large))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(cosmetic.rewardName), \(statusDescription)")
    }

    @ViewBuilder
    private var statusLine: some View {
        switch state {
        case .inUse:
            Text("In use").foregroundStyle(Palette.accent)
        case .ready:
            Text("Yours").foregroundStyle(Palette.jade)
        case .locked(let source):
            Text(source).foregroundStyle(Palette.inkSoft)
        case .needsStars(let needed, let earned):
            Text("\(earned) / \(needed) stars\non the Path").foregroundStyle(Palette.inkSoft)
        case .needsBonusStars(let needed, let earned):
            Text("\(earned) / \(needed)\nbonus stars").foregroundStyle(Palette.inkSoft)
        case .needsPro:
            Text("Pro").foregroundStyle(Palette.inkSoft)
        }
    }

    private var statusDescription: String {
        switch state {
        case .inUse: "in use"
        case .ready: "unlocked"
        case .locked(let source): "locked, comes with \(source)"
        case .needsStars(let needed, let earned): "locked, comes with \(needed) stars on the Path, you have \(earned)"
        case .needsBonusStars(let needed, let earned): "locked, comes with \(needed) dark-orange stars from bonus stops, you have \(earned)"
        case .needsPro: "locked, comes with Pro"
        }
    }
}

struct CosmeticGrid: View {
    let options: [Cosmetic]
    let access: CollectionAccess
    let newIDs: Set<String>
    let columns: [GridItem]
    let onNeedsPro: () -> Void

    @EnvironmentObject private var style: StyleSettings

    var body: some View {
        LazyVGrid(columns: columns, spacing: Spacing.small) {
            ForEach(options) { cosmetic in
                tile(for: cosmetic)
            }
        }
    }

    @ViewBuilder
    private func tile(for cosmetic: Cosmetic) -> some View {
        let state = CosmeticTileState(cosmetic: cosmetic, selection: style.selection, access: access)
        let face = CosmeticTile(cosmetic: cosmetic, state: state, isNew: newIDs.contains(cosmetic.id))
        switch state {
        case .inUse, .ready:
            Button { style.choose(cosmetic) } label: { face }
                .buttonStyle(.plain)
                .accessibilityAddTraits(state == .inUse ? .isSelected : [])
        case .needsPro:
            Button(action: onNeedsPro) { face }
                .buttonStyle(.plain)
                .accessibilityHint("Shows what Pro adds")
        case .locked, .needsStars, .needsBonusStars:
            face
        }
    }
}

struct CosmeticPreview: View {
    let cosmetic: Cosmetic

    private struct Focus {
        let centre: UnitPoint
        let zoom: CGFloat
    }

    private static let boardCornerRadius: CGFloat = 8
    private static let boardFrets = 4
    private static let boardStrings = 3
    private static let markerSize: CGFloat = 30
    private static let markerRing: CGFloat = 2.5
    private static let inlaySize: CGFloat = 8
    private static let starInlaySize: CGFloat = 10
    private static let fretWidth: CGFloat = 2
    private static let stringWidth: CGFloat = 1.5
    private static let inlayPosition = UnitPoint(x: 0.5, y: 0.375)
    private static let hatFocus = Focus(centre: UnitPoint(x: 0.5, y: 0.31), zoom: 1.45)
    private static let glassesFocus = Focus(centre: UnitPoint(x: 0.5, y: 0.5), zoom: 2.3)
    private static let neckFocus = Focus(centre: UnitPoint(x: 0.5, y: 0.74), zoom: 1.7)

    var body: some View {
        switch cosmetic.slot {
        case .fretboard:
            board(FretboardLook.look(for: cosmetic) ?? .rosewood)
        case .marker:
            Circle()
                .fill((MarkerLook.look(for: cosmetic) ?? .orange).fill)
                .overlay { Circle().strokeBorder(Palette.onAccent, lineWidth: Self.markerRing) }
                .frame(width: Self.markerSize, height: Self.markerSize)
                .cutShadow()
        case .flame:
            Image(decorative: (FlameLook.look(for: cosmetic) ?? .classic).assetName(for: .large))
                .resizable()
                .scaledToFit()
        case .feathers:
            CompanionView(look: CompanionLook(wearing: [cosmetic]))
        case .hat:
            piece(focus: Self.hatFocus)
        case .glasses:
            piece(focus: Self.glassesFocus)
        case .neck:
            piece(focus: Self.neckFocus)
        }
    }

    @ViewBuilder
    private func piece(focus: Focus) -> some View {
        if let assetName = CompanionLook.assetName(for: cosmetic) {
            GeometryReader { proxy in
                let side = min(proxy.size.width, proxy.size.height)
                ZStack {
                    Image(decorative: "\(assetName)-edge").resizable().scaledToFit()
                    Image(decorative: assetName).resizable().scaledToFit()
                }
                .frame(width: side, height: side)
                .scaleEffect(focus.zoom, anchor: focus.centre)
                .offset(x: (0.5 - focus.centre.x) * side, y: (0.5 - focus.centre.y) * side)
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
        } else {
            Image(systemName: "circle.slash")
                .font(Typeface.stat)
                .foregroundStyle(Palette.inkSoft)
        }
    }

    private func board(_ look: FretboardLook) -> some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                LinearGradient(colors: [look.boardTop, look.boardBottom], startPoint: .top, endPoint: .bottom)
                ForEach(1...Self.boardFrets, id: \.self) { fret in
                    look.fret
                        .frame(width: Self.fretWidth)
                        .position(x: size.width * CGFloat(fret) / CGFloat(Self.boardFrets + 1), y: size.height / 2)
                }
                ForEach(1...Self.boardStrings, id: \.self) { string in
                    look.string
                        .frame(height: Self.stringWidth)
                        .position(x: size.width / 2, y: size.height * CGFloat(string) / CGFloat(Self.boardStrings + 1))
                }
                inlay(look)
                    .position(x: size.width * Self.inlayPosition.x, y: size.height * Self.inlayPosition.y)
            }
        }
        .clipShape(.rect(cornerRadius: Self.boardCornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: Self.boardCornerRadius)
                .strokeBorder(look.edge, lineWidth: Sizing.panelBorder)
        }
        .cutShadow()
    }

    @ViewBuilder
    private func inlay(_ look: FretboardLook) -> some View {
        switch look.inlayShape {
        case .dot:
            Circle().fill(look.inlay).frame(width: Self.inlaySize, height: Self.inlaySize)
        case .star:
            Image(systemName: "star.fill")
                .resizable()
                .scaledToFit()
                .foregroundStyle(look.inlay)
                .frame(width: Self.starInlaySize, height: Self.starInlaySize)
        }
    }
}
