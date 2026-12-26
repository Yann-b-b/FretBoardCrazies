import Foundation

enum CosmeticSlot: String, CaseIterable, Identifiable {
    case fretboard
    case marker
    case flame
    case feathers
    case hat
    case glasses
    case neck

    static let drillLooks: [CosmeticSlot] = [.fretboard, .marker, .flame]
    static let companionWardrobe: [CosmeticSlot] = [.feathers, .hat, .glasses, .neck]

    var id: Self { self }

    var title: String {
        switch self {
        case .fretboard: "Fretboard"
        case .marker: "Markers"
        case .flame: "Flame"
        case .feathers: "Feathers"
        case .hat: "Hats"
        case .glasses: "Glasses"
        case .neck: "Neck"
        }
    }
}

enum UnlockRule: Equatable {
    case always
    case trophy(String)
    case belt(Belt)
    case gift(Int)
    case pro
}

struct Cosmetic: Identifiable, Equatable {
    let id: String
    let slot: CosmeticSlot
    let title: String
    let unlock: UnlockRule

    var rewardName: String {
        switch slot {
        case .fretboard: "\(title) board"
        case .marker: "\(title) markers"
        case .flame: "\(title) flame"
        case .feathers: "\(title) feathers"
        case .hat, .glasses, .neck: title
        }
    }
}

enum Cosmetics {
    static let rosewood = Cosmetic(id: "board-rosewood", slot: .fretboard, title: "Rosewood", unlock: .always)
    static let maple = Cosmetic(id: "board-maple", slot: .fretboard, title: "Maple", unlock: .trophy(Achievements.fiftyInADay.id))
    static let walnut = Cosmetic(id: "board-walnut", slot: .fretboard, title: "Walnut", unlock: .trophy(Achievements.fiveHundredNotes.id))
    static let cherry = Cosmetic(id: "board-cherry", slot: .fretboard, title: "Cherry", unlock: .trophy(Achievements.hundredInADay.id))
    static let ebony = Cosmetic(id: "board-ebony", slot: .fretboard, title: "Ebony", unlock: .trophy(Achievements.twoThousandNotes.id))
    static let ocean = Cosmetic(id: "board-ocean", slot: .fretboard, title: "Ocean", unlock: .trophy(Achievements.thirtyDays.id))
    static let midnight = Cosmetic(id: "board-midnight", slot: .fretboard, title: "Midnight", unlock: .pro)

    static let orangeMarker = Cosmetic(id: "marker-orange", slot: .marker, title: "Orange", unlock: .always)
    static let jadeMarker = Cosmetic(id: "marker-jade", slot: .marker, title: "Jade", unlock: .trophy(Achievements.firstNotes.id))
    static let skyMarker = Cosmetic(id: "marker-sky", slot: .marker, title: "Sky", unlock: .trophy(Achievements.threeDays.id))
    static let roseMarker = Cosmetic(id: "marker-rose", slot: .marker, title: "Rose", unlock: .trophy(Achievements.fiveQuests.id))
    static let violetMarker = Cosmetic(id: "marker-violet", slot: .marker, title: "Violet", unlock: .trophy(Achievements.sevenDays.id))
    static let sunnyMarker = Cosmetic(id: "marker-sunny", slot: .marker, title: "Sunny", unlock: .trophy(Achievements.perfectDay.id))
    static let pearlMarker = Cosmetic(id: "marker-pearl", slot: .marker, title: "Pearl", unlock: .trophy(Achievements.stringMaster.id))

    static let classicFlame = Cosmetic(id: "flame-classic", slot: .flame, title: "Classic", unlock: .always)
    static let blueFlame = Cosmetic(id: "flame-blue", slot: .flame, title: "Blue", unlock: .trophy(Achievements.tenCombo.id))
    static let roseFlame = Cosmetic(id: "flame-rose", slot: .flame, title: "Rose", unlock: .trophy(Achievements.twentyFiveCombo.id))
    static let jadeFlame = Cosmetic(id: "flame-jade", slot: .flame, title: "Jade", unlock: .trophy(Achievements.fiftyCombo.id))
    static let violetFlame = Cosmetic(id: "flame-violet", slot: .flame, title: "Violet", unlock: .trophy(Achievements.twentyFiveQuests.id))
    static let goldenFlame = Cosmetic(id: "flame-gold", slot: .flame, title: "Golden", unlock: .pro)

    static let orangeFeathers = Cosmetic(id: "feathers-orange", slot: .feathers, title: "Orange", unlock: .always)
    static let tealFeathers = Cosmetic(id: "feathers-teal", slot: .feathers, title: "Teal", unlock: .gift(1))
    static let roseFeathers = Cosmetic(id: "feathers-rose", slot: .feathers, title: "Rose", unlock: .gift(3))
    static let skyFeathers = Cosmetic(id: "feathers-sky", slot: .feathers, title: "Sky", unlock: .gift(5))
    static let violetFeathers = Cosmetic(id: "feathers-violet", slot: .feathers, title: "Violet", unlock: .gift(7))
    static let goldFeathers = Cosmetic(id: "feathers-gold", slot: .feathers, title: "Golden", unlock: .pro)

    static let noHat = Cosmetic(id: "hat-none", slot: .hat, title: "None", unlock: .always)
    static let daisy = Cosmetic(id: "hat-daisy", slot: .hat, title: "Daisy", unlock: .gift(2))
    static let partyHat = Cosmetic(id: "hat-party", slot: .hat, title: "Party hat", unlock: .gift(8))
    static let beanie = Cosmetic(id: "hat-beanie", slot: .hat, title: "Beanie", unlock: .belt(.yellow))
    static let headphones = Cosmetic(id: "hat-headphones", slot: .hat, title: "Headphones", unlock: .belt(.green))
    static let topHat = Cosmetic(id: "hat-tophat", slot: .hat, title: "Top hat", unlock: .belt(.purple))
    static let headband = Cosmetic(id: "hat-headband", slot: .hat, title: "Headband", unlock: .belt(.black))
    static let crown = Cosmetic(id: "hat-crown", slot: .hat, title: "Crown", unlock: .pro)

    static let noGlasses = Cosmetic(id: "glasses-none", slot: .glasses, title: "None", unlock: .always)
    static let shades = Cosmetic(id: "glasses-shades", slot: .glasses, title: "Shades", unlock: .gift(4))
    static let roundGlasses = Cosmetic(id: "glasses-round", slot: .glasses, title: "Specs", unlock: .belt(.orange))
    static let starShades = Cosmetic(id: "glasses-stars", slot: .glasses, title: "Star shades", unlock: .pro)

    static let noNeckwear = Cosmetic(id: "neck-none", slot: .neck, title: "None", unlock: .always)
    static let bandana = Cosmetic(id: "neck-bandana", slot: .neck, title: "Bandana", unlock: .gift(6))
    static let scarf = Cosmetic(id: "neck-scarf", slot: .neck, title: "Scarf", unlock: .belt(.blue))
    static let bowTie = Cosmetic(id: "neck-bowtie", slot: .neck, title: "Bow tie", unlock: .belt(.brown))

    static let all = [
        rosewood, maple, walnut, cherry, ebony, ocean, midnight,
        orangeMarker, jadeMarker, skyMarker, roseMarker, violetMarker, sunnyMarker, pearlMarker,
        classicFlame, blueFlame, roseFlame, jadeFlame, violetFlame, goldenFlame,
        orangeFeathers, tealFeathers, roseFeathers, skyFeathers, violetFeathers, goldFeathers,
        noHat, daisy, partyHat, beanie, headphones, topHat, headband, crown,
        noGlasses, shades, roundGlasses, starShades,
        noNeckwear, bandana, scarf, bowTie
    ]

    static let unlockRuleSummary = "Trophies unlock looks for the drill, belts unlock Riff's big outfits, and every \(Gifts.questsPerGift) daily quests open a gift with a small accessory."

    static func options(for slot: CosmeticSlot) -> [Cosmetic] {
        all.filter { $0.slot == slot }
    }

    static func defaultOption(for slot: CosmeticSlot) -> Cosmetic {
        switch slot {
        case .fretboard: rosewood
        case .marker: orangeMarker
        case .flame: classicFlame
        case .feathers: orangeFeathers
        case .hat: noHat
        case .glasses: noGlasses
        case .neck: noNeckwear
        }
    }

    static func unlocked(by achievement: Achievement) -> Cosmetic? {
        all.first { $0.unlock == .trophy(achievement.id) }
    }

    static func unlocked(by belt: Belt) -> Cosmetic? {
        all.first { $0.unlock == .belt(belt) }
    }

    static func gift(number: Int) -> Cosmetic? {
        all.first { $0.unlock == .gift(number) }
    }
}

struct CollectionAccess: Equatable {
    let earnedTrophyIDs: Set<String>
    let bestBelt: Belt
    let giftsOpened: Int
    let isPro: Bool

    init(earnedTrophyIDs: Set<String>, bestBelt: Belt, giftsOpened: Int, isPro: Bool) {
        self.earnedTrophyIDs = earnedTrophyIDs
        self.bestBelt = bestBelt
        self.giftsOpened = giftsOpened
        self.isPro = isPro
    }

    init(record: PlayerRecord, isPro: Bool) {
        self.init(
            earnedTrophyIDs: Achievements.earnedIDs(in: record),
            bestBelt: record.bestBelt,
            giftsOpened: record.giftsOpened,
            isPro: isPro
        )
    }

    func isUnlocked(_ cosmetic: Cosmetic) -> Bool {
        switch cosmetic.unlock {
        case .always: true
        case .trophy(let id): earnedTrophyIDs.contains(id)
        case .belt(let belt): !belt.outranks(bestBelt)
        case .gift(let number): number <= giftsOpened
        case .pro: isPro
        }
    }

    func earnedIDs() -> Set<String> {
        Set(Cosmetics.all.filter { $0.unlock != .always && isUnlocked($0) }.map(\.id))
    }
}

struct StyleSelection: Equatable {
    private(set) var chosenIDs: [CosmeticSlot: String] = [:]

    init(chosenIDs: [CosmeticSlot: String] = [:]) {
        self.chosenIDs = chosenIDs
    }

    mutating func choose(_ cosmetic: Cosmetic) {
        chosenIDs[cosmetic.slot] = cosmetic.id
    }

    func chosen(_ slot: CosmeticSlot) -> Cosmetic {
        Cosmetics.options(for: slot).first { $0.id == chosenIDs[slot] } ?? Cosmetics.defaultOption(for: slot)
    }

    func active(_ slot: CosmeticSlot, access: CollectionAccess) -> Cosmetic {
        let choice = chosen(slot)
        return access.isUnlocked(choice) ? choice : Cosmetics.defaultOption(for: slot)
    }
}
