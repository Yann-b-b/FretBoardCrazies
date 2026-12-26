import SwiftUI

struct FretboardLook: Equatable {
    enum InlayShape {
        case dot, star
    }

    let boardTop: Color
    let boardBottom: Color
    let fret: Color
    let nut: Color
    let string: Color
    let stringGlow: Color
    let inlay: Color
    let inlayShape: InlayShape
    let edge: Color
    let unseenDot: Color

    static let rosewood = FretboardLook(
        boardTop: Palette.rosewoodLight,
        boardBottom: Palette.rosewoodDark,
        fret: Palette.brass.opacity(0.75),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.8),
        stringGlow: Palette.gold,
        inlay: Palette.pearl.opacity(0.5),
        inlayShape: .dot,
        edge: Palette.bone.opacity(0.5),
        unseenDot: Palette.pearl.opacity(0.45)
    )

    static let maple = FretboardLook(
        boardTop: Color(red: 0.94, green: 0.81, blue: 0.58),
        boardBottom: Color(red: 0.84, green: 0.66, blue: 0.41),
        fret: Color(red: 0.52, green: 0.46, blue: 0.40),
        nut: Color(red: 0.33, green: 0.21, blue: 0.13),
        string: Color(red: 0.36, green: 0.31, blue: 0.28).opacity(0.85),
        stringGlow: Color(red: 0.93, green: 0.36, blue: 0.08),
        inlay: Color(red: 0.25, green: 0.15, blue: 0.09).opacity(0.6),
        inlayShape: .dot,
        edge: Color(red: 0.42, green: 0.23, blue: 0.12).opacity(0.5),
        unseenDot: Color(red: 0.25, green: 0.15, blue: 0.09).opacity(0.5)
    )

    static let walnut = FretboardLook(
        boardTop: Color(red: 0.47, green: 0.31, blue: 0.20),
        boardBottom: Color(red: 0.34, green: 0.21, blue: 0.13),
        fret: Palette.brass.opacity(0.85),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.85),
        stringGlow: Palette.gold,
        inlay: Palette.pearl.opacity(0.6),
        inlayShape: .dot,
        edge: Palette.bone.opacity(0.5),
        unseenDot: Palette.pearl.opacity(0.5)
    )

    static let ebony = FretboardLook(
        boardTop: Color(red: 0.14, green: 0.13, blue: 0.13),
        boardBottom: Color(red: 0.05, green: 0.05, blue: 0.06),
        fret: Color(red: 0.80, green: 0.82, blue: 0.85).opacity(0.8),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.85),
        stringGlow: Palette.gold,
        inlay: Color.white.opacity(0.6),
        inlayShape: .dot,
        edge: Color(red: 0.80, green: 0.82, blue: 0.85).opacity(0.5),
        unseenDot: Color.white.opacity(0.45)
    )

    static let midnight = FretboardLook(
        boardTop: Color(red: 0.11, green: 0.18, blue: 0.38),
        boardBottom: Color(red: 0.04, green: 0.07, blue: 0.20),
        fret: Palette.gold.opacity(0.8),
        nut: Palette.gold,
        string: Color(red: 0.86, green: 0.89, blue: 0.96).opacity(0.85),
        stringGlow: Color(red: 0.45, green: 0.90, blue: 0.95),
        inlay: Palette.gold.opacity(0.85),
        inlayShape: .star,
        edge: Palette.gold.opacity(0.7),
        unseenDot: Color(red: 0.86, green: 0.89, blue: 0.96).opacity(0.5)
    )

    static let cherry = FretboardLook(
        boardTop: Color(red: 0.62, green: 0.17, blue: 0.14),
        boardBottom: Color(red: 0.40, green: 0.09, blue: 0.09),
        fret: Palette.brass.opacity(0.85),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.85),
        stringGlow: Palette.gold,
        inlay: Palette.pearl.opacity(0.65),
        inlayShape: .dot,
        edge: Palette.bone.opacity(0.5),
        unseenDot: Palette.pearl.opacity(0.5)
    )

    static let ocean = FretboardLook(
        boardTop: Color(red: 0.10, green: 0.45, blue: 0.47),
        boardBottom: Color(red: 0.05, green: 0.28, blue: 0.33),
        fret: Color(red: 0.80, green: 0.82, blue: 0.85).opacity(0.8),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.85),
        stringGlow: Palette.gold,
        inlay: Color(red: 0.72, green: 0.95, blue: 0.90).opacity(0.7),
        inlayShape: .dot,
        edge: Color(red: 0.72, green: 0.95, blue: 0.90).opacity(0.5),
        unseenDot: Color(red: 0.72, green: 0.95, blue: 0.90).opacity(0.5)
    )

    static let forest = FretboardLook(
        boardTop: Color(red: 0.18, green: 0.38, blue: 0.27),
        boardBottom: Color(red: 0.09, green: 0.24, blue: 0.17),
        fret: Palette.brass.opacity(0.85),
        nut: Palette.bone,
        string: Palette.steel.opacity(0.85),
        stringGlow: Palette.gold,
        inlay: Palette.pearl.opacity(0.65),
        inlayShape: .dot,
        edge: Palette.brass.opacity(0.6),
        unseenDot: Palette.pearl.opacity(0.5)
    )

    static func look(for cosmetic: Cosmetic) -> FretboardLook? {
        switch cosmetic {
        case Cosmetics.rosewood: rosewood
        case Cosmetics.maple: maple
        case Cosmetics.walnut: walnut
        case Cosmetics.cherry: cherry
        case Cosmetics.ebony: ebony
        case Cosmetics.ocean: ocean
        case Cosmetics.forest: forest
        case Cosmetics.midnight: midnight
        default: nil
        }
    }
}

struct MarkerLook: Equatable {
    let fill: Color

    static let orange = MarkerLook(fill: Palette.accent)

    static func look(for cosmetic: Cosmetic) -> MarkerLook? {
        switch cosmetic {
        case Cosmetics.orangeMarker: orange
        case Cosmetics.jadeMarker: MarkerLook(fill: Color(red: 0.16, green: 0.66, blue: 0.48))
        case Cosmetics.skyMarker: MarkerLook(fill: Color(red: 0.20, green: 0.58, blue: 0.90))
        case Cosmetics.roseMarker: MarkerLook(fill: Color(red: 0.91, green: 0.36, blue: 0.52))
        case Cosmetics.violetMarker: MarkerLook(fill: Color(red: 0.55, green: 0.42, blue: 0.86))
        case Cosmetics.tealMarker: MarkerLook(fill: Color(red: 0.05, green: 0.58, blue: 0.62))
        case Cosmetics.amberMarker: MarkerLook(fill: Color(red: 0.85, green: 0.55, blue: 0.05))
        case Cosmetics.crimsonMarker: MarkerLook(fill: Color(red: 0.78, green: 0.16, blue: 0.20))
        case Cosmetics.slateMarker: MarkerLook(fill: Color(red: 0.36, green: 0.42, blue: 0.52))
        default: nil
        }
    }
}

struct FlameLook: Equatable {
    let assetPrefix: String

    static let classic = FlameLook(assetPrefix: "flame")

    static func look(for cosmetic: Cosmetic) -> FlameLook? {
        switch cosmetic {
        case Cosmetics.classicFlame: classic
        case Cosmetics.blueFlame: FlameLook(assetPrefix: "flame-blue")
        case Cosmetics.roseFlame: FlameLook(assetPrefix: "flame-rose")
        case Cosmetics.jadeFlame: FlameLook(assetPrefix: "flame-jade")
        case Cosmetics.violetFlame: FlameLook(assetPrefix: "flame-violet")
        case Cosmetics.goldenFlame: FlameLook(assetPrefix: "flame-gold")
        default: nil
        }
    }

    func assetName(for size: FlameSize) -> String {
        switch size {
        case .small: "\(assetPrefix)-small"
        case .large: "\(assetPrefix)-large"
        }
    }
}

struct ActiveStyle: Equatable {
    let fretboard: FretboardLook
    let marker: MarkerLook
    let flame: FlameLook
    let companion: CompanionLook

    static let standard = ActiveStyle(fretboard: .rosewood, marker: .orange, flame: .classic, companion: .plain)

    init(fretboard: FretboardLook, marker: MarkerLook, flame: FlameLook, companion: CompanionLook) {
        self.fretboard = fretboard
        self.marker = marker
        self.flame = flame
        self.companion = companion
    }

    init(selection: StyleSelection, access: CollectionAccess) {
        fretboard = FretboardLook.look(for: selection.active(.fretboard, access: access)) ?? .rosewood
        marker = MarkerLook.look(for: selection.active(.marker, access: access)) ?? .orange
        flame = FlameLook.look(for: selection.active(.flame, access: access)) ?? .classic
        companion = CompanionLook(wearing: CosmeticSlot.companionWardrobe.map { selection.active($0, access: access) })
    }
}

extension EnvironmentValues {
    @Entry var activeStyle = ActiveStyle.standard
}
