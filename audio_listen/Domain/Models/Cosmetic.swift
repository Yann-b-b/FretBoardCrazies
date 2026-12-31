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
    case farGoal(String)
    case stars(Int)
    case bonusStars(Int)
    case pro
}

struct Cosmetic: Identifiable, Equatable {
    let id: String
    let slot: CosmeticSlot
    let title: String
    let unlock: UnlockRule

    var isBoughtWithBonusStars: Bool {
        if case .bonusStars = unlock { return true }
        return false
    }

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
    static let maple = Cosmetic(id: "board-maple", slot: .fretboard, title: "Maple", unlock: .stars(5))
    static let walnut = Cosmetic(id: "board-walnut", slot: .fretboard, title: "Walnut", unlock: .stars(12))
    static let cherry = Cosmetic(id: "board-cherry", slot: .fretboard, title: "Cherry", unlock: .stars(20))
    static let ebony = Cosmetic(id: "board-ebony", slot: .fretboard, title: "Ebony", unlock: .stars(32))
    static let ocean = Cosmetic(id: "board-ocean", slot: .fretboard, title: "Ocean", unlock: .stars(45))
    static let forest = Cosmetic(id: "board-forest", slot: .fretboard, title: "Forest", unlock: .stars(60))
    static let midnight = Cosmetic(id: "board-midnight", slot: .fretboard, title: "Midnight", unlock: .pro)

    static let orangeMarker = Cosmetic(id: "marker-orange", slot: .marker, title: "Orange", unlock: .always)
    static let jadeMarker = Cosmetic(id: "marker-jade", slot: .marker, title: "Jade", unlock: .trophy(Achievements.firstNotes.id))
    static let skyMarker = Cosmetic(id: "marker-sky", slot: .marker, title: "Sky", unlock: .trophy(Achievements.threeDayHabit.id))
    static let roseMarker = Cosmetic(id: "marker-rose", slot: .marker, title: "Rose", unlock: .trophy(Achievements.tenStreak.id))
    static let violetMarker = Cosmetic(id: "marker-violet", slot: .marker, title: "Violet", unlock: .trophy(Achievements.firstNoteMastered.id))
    static let tealMarker = Cosmetic(id: "marker-teal", slot: .marker, title: "Teal", unlock: .trophy(Achievements.sevenDayHabit.id))
    static let amberMarker = Cosmetic(id: "marker-amber", slot: .marker, title: "Amber", unlock: .trophy(Achievements.twelveNotesMastered.id))
    static let crimsonMarker = Cosmetic(id: "marker-crimson", slot: .marker, title: "Crimson", unlock: .trophy(Achievements.twoStringsMastered.id))
    static let slateMarker = Cosmetic(id: "marker-slate", slot: .marker, title: "Slate", unlock: .trophy(Achievements.fiveThousandNotes.id))

    static let classicFlame = Cosmetic(id: "flame-classic", slot: .flame, title: "Classic", unlock: .always)
    static let blueFlame = Cosmetic(id: "flame-blue", slot: .flame, title: "Blue", unlock: .trophy(Achievements.twentyFiveStreak.id))
    static let roseFlame = Cosmetic(id: "flame-rose", slot: .flame, title: "Rose", unlock: .trophy(Achievements.fiftyStreak.id))
    static let jadeFlame = Cosmetic(id: "flame-jade", slot: .flame, title: "Jade", unlock: .trophy(Achievements.thirtyDayHabit.id))
    static let violetFlame = Cosmetic(id: "flame-violet", slot: .flame, title: "Violet", unlock: .trophy(Achievements.hundredStreak.id))
    static let goldenFlame = Cosmetic(id: "flame-gold", slot: .flame, title: "Golden", unlock: .pro)

    static let orangeFeathers = Cosmetic(id: "feathers-orange", slot: .feathers, title: "Orange", unlock: .always)
    static let tealFeathers = Cosmetic(id: "feathers-teal", slot: .feathers, title: "Teal", unlock: .gift(1))
    static let roseFeathers = Cosmetic(id: "feathers-rose", slot: .feathers, title: "Rose", unlock: .gift(3))
    static let skyFeathers = Cosmetic(id: "feathers-sky", slot: .feathers, title: "Sky", unlock: .gift(5))
    static let violetFeathers = Cosmetic(id: "feathers-violet", slot: .feathers, title: "Violet", unlock: .gift(7))
    static let mintFeathers = Cosmetic(id: "feathers-mint", slot: .feathers, title: "Mint", unlock: .gift(9))
    static let berryFeathers = Cosmetic(id: "feathers-berry", slot: .feathers, title: "Berry", unlock: .gift(11))
    static let emeraldFeathers = Cosmetic(id: "feathers-emerald", slot: .feathers, title: "Emerald", unlock: .farGoal(FarGoals.tenThousandNotes.id))
    static let starryFeathers = Cosmetic(id: "feathers-starry", slot: .feathers, title: "Starry", unlock: .farGoal(FarGoals.fiftyThousandNotes.id))
    static let snowyFeathers = Cosmetic(id: "feathers-snowy", slot: .feathers, title: "Snowy", unlock: .farGoal(FarGoals.twoHundredGoldenFeathers.id))
    static let emberFeathers = Cosmetic(id: "feathers-ember", slot: .feathers, title: "Ember", unlock: .bonusStars(2))
    static let sandFeathers = Cosmetic(id: "feathers-sand", slot: .feathers, title: "Sand", unlock: .bonusStars(6))
    static let mossFeathers = Cosmetic(id: "feathers-moss", slot: .feathers, title: "Moss", unlock: .bonusStars(12))
    static let cocoaFeathers = Cosmetic(id: "feathers-cocoa", slot: .feathers, title: "Cocoa", unlock: .bonusStars(18))
    static let lagoonFeathers = Cosmetic(id: "feathers-lagoon", slot: .feathers, title: "Lagoon", unlock: .bonusStars(24))
    static let wineFeathers = Cosmetic(id: "feathers-wine", slot: .feathers, title: "Wine", unlock: .bonusStars(32))
    static let plumFeathers = Cosmetic(id: "feathers-plum", slot: .feathers, title: "Plum", unlock: .bonusStars(40))
    static let inkFeathers = Cosmetic(id: "feathers-ink", slot: .feathers, title: "Ink", unlock: .bonusStars(48))
    static let goldFeathers = Cosmetic(id: "feathers-gold", slot: .feathers, title: "Golden", unlock: .pro)

    static let noHat = Cosmetic(id: "hat-none", slot: .hat, title: "None", unlock: .always)
    static let daisy = Cosmetic(id: "hat-daisy", slot: .hat, title: "Daisy", unlock: .gift(2))
    static let partyHat = Cosmetic(id: "hat-party", slot: .hat, title: "Party hat", unlock: .gift(8))
    static let roseBeanie = Cosmetic(id: "hat-rosebeanie", slot: .hat, title: "Rose beanie", unlock: .gift(12))
    static let beanie = Cosmetic(id: "hat-beanie", slot: .hat, title: "Beanie", unlock: .belt(.yellow))
    static let headphones = Cosmetic(id: "hat-headphones", slot: .hat, title: "Headphones", unlock: .belt(.green))
    static let topHat = Cosmetic(id: "hat-tophat", slot: .hat, title: "Top hat", unlock: .belt(.purple))
    static let headband = Cosmetic(id: "hat-headband", slot: .hat, title: "Headband", unlock: .belt(.black))
    static let explorerHat = Cosmetic(id: "hat-explorer", slot: .hat, title: "Explorer hat", unlock: .farGoal(FarGoals.pathFinished.id))
    static let graduationCap = Cosmetic(id: "hat-graduation", slot: .hat, title: "Grad cap", unlock: .farGoal(FarGoals.twoHundredDays.id))
    static let laurelWreath = Cosmetic(id: "hat-laurel", slot: .hat, title: "Laurels", unlock: .farGoal(FarGoals.yearOfDays.id))
    static let wizardHat = Cosmetic(id: "hat-wizard", slot: .hat, title: "Wizard hat", unlock: .farGoal(FarGoals.twentyFiveThousandNotes.id))
    static let halo = Cosmetic(id: "hat-halo", slot: .hat, title: "Halo", unlock: .farGoal(FarGoals.hundredThousandNotes.id))
    static let crown = Cosmetic(id: "hat-crown", slot: .hat, title: "Crown", unlock: .pro)

    static let noGlasses = Cosmetic(id: "glasses-none", slot: .glasses, title: "None", unlock: .always)
    static let shades = Cosmetic(id: "glasses-shades", slot: .glasses, title: "Shades", unlock: .gift(4))
    static let roundGlasses = Cosmetic(id: "glasses-round", slot: .glasses, title: "Specs", unlock: .belt(.orange))
    static let monocle = Cosmetic(id: "glasses-monocle", slot: .glasses, title: "Monocle", unlock: .farGoal(FarGoals.threeBlackBelts.id))
    static let starShades = Cosmetic(id: "glasses-stars", slot: .glasses, title: "Star shades", unlock: .pro)

    static let noNeckwear = Cosmetic(id: "neck-none", slot: .neck, title: "None", unlock: .always)
    static let bandana = Cosmetic(id: "neck-bandana", slot: .neck, title: "Bandana", unlock: .gift(6))
    static let tealBandana = Cosmetic(id: "neck-tealbandana", slot: .neck, title: "Teal bandana", unlock: .gift(10))
    static let scarf = Cosmetic(id: "neck-scarf", slot: .neck, title: "Scarf", unlock: .belt(.blue))
    static let bowTie = Cosmetic(id: "neck-bowtie", slot: .neck, title: "Bow tie", unlock: .belt(.brown))
    static let senseiScarf = Cosmetic(id: "neck-sensei", slot: .neck, title: "Sensei scarf", unlock: .farGoal(FarGoals.twoBlackBelts.id))
    static let medal = Cosmetic(id: "neck-medal", slot: .neck, title: "Medal", unlock: .farGoal(FarGoals.fiftyGoldenFeathers.id))

    static let all = [
        rosewood, maple, walnut, cherry, ebony, ocean, forest, midnight,
        orangeMarker, jadeMarker, skyMarker, roseMarker, violetMarker, tealMarker, amberMarker, crimsonMarker, slateMarker,
        classicFlame, blueFlame, roseFlame, jadeFlame, violetFlame, goldenFlame,
        orangeFeathers, tealFeathers, roseFeathers, skyFeathers, violetFeathers, mintFeathers, berryFeathers,
        emeraldFeathers, starryFeathers, snowyFeathers, goldFeathers,
        emberFeathers, sandFeathers, mossFeathers, cocoaFeathers, lagoonFeathers, wineFeathers, plumFeathers, inkFeathers,
        noHat, daisy, partyHat, roseBeanie, beanie, headphones, topHat, headband,
        explorerHat, graduationCap, laurelWreath, wizardHat, halo, crown,
        noGlasses, shades, roundGlasses, monocle, starShades,
        noNeckwear, bandana, tealBandana, scarf, bowTie, senseiScarf, medal
    ]

    static let trophyThatOnceUnlockedBoard = [
        maple.id: Achievements.hundredInADay.id,
        walnut.id: Achievements.fiveHundredNotes.id,
        cherry.id: Achievements.oneStringMastered.id,
        ebony.id: Achievements.thousandNotes.id,
        ocean.id: Achievements.fourStringsMastered.id,
        forest.id: Achievements.hundredDayHabit.id
    ]

    static func boardsOwnedThroughTrophies(in record: PlayerRecord) -> Set<String> {
        let earnedTrophyIDs = Achievements.earnedIDs(in: record)
        return Set(trophyThatOnceUnlockedBoard.filter { earnedTrophyIDs.contains($0.value) }.keys)
    }

    static func unlocked(byStarsRisingFrom starsBefore: Int, to starsNow: Int) -> [Cosmetic] {
        all.filter { cosmetic in
            guard case .stars(let needed) = cosmetic.unlock else { return false }
            return starsBefore < needed && needed <= starsNow
        }
    }

    static func unlocked(byBonusStarsRisingFrom starsBefore: Int, to starsNow: Int) -> [Cosmetic] {
        all.filter { cosmetic in
            guard case .bonusStars(let needed) = cosmetic.unlock else { return false }
            return starsBefore < needed && needed <= starsNow
        }
    }

    static func options(for slot: CosmeticSlot, boughtWithBonusStars: Bool) -> [Cosmetic] {
        options(for: slot).filter { $0.isBoughtWithBonusStars == boughtWithBonusStars }
    }

    static let wardrobeRuleSummary = "Belts, gifts and far goals dress \(Gifts.recipientName). Every \(Gifts.questsPerGift) daily quests open a gift."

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

    static func unlocked(by farGoal: FarGoal) -> Cosmetic? {
        all.first { $0.unlock == .farGoal(farGoal.id) }
    }

    static func gift(number: Int) -> Cosmetic? {
        all.first { $0.unlock == .gift(number) }
    }
}

struct CollectionAccess: Equatable {
    let earnedTrophyIDs: Set<String>
    let reachedFarGoalIDs: Set<String>
    let bestBelt: Belt
    let giftsOpened: Int
    let pathStars: Int
    let bonusStars: Int
    let keptCosmeticIDs: Set<String>
    let isPro: Bool

    init(
        earnedTrophyIDs: Set<String>,
        reachedFarGoalIDs: Set<String> = [],
        bestBelt: Belt,
        giftsOpened: Int,
        pathStars: Int = 0,
        bonusStars: Int = 0,
        keptCosmeticIDs: Set<String> = [],
        isPro: Bool
    ) {
        self.earnedTrophyIDs = earnedTrophyIDs
        self.reachedFarGoalIDs = reachedFarGoalIDs
        self.bestBelt = bestBelt
        self.giftsOpened = giftsOpened
        self.pathStars = pathStars
        self.bonusStars = bonusStars
        self.keptCosmeticIDs = keptCosmeticIDs
        self.isPro = isPro
    }

    init(record: PlayerRecord, pathStars: Int, bonusStars: Int, isPro: Bool) {
        self.init(
            earnedTrophyIDs: Achievements.earnedIDs(in: record),
            reachedFarGoalIDs: FarGoals.reachedIDs(in: record),
            bestBelt: record.bestBelt,
            giftsOpened: record.giftsOpened,
            pathStars: pathStars,
            bonusStars: bonusStars,
            keptCosmeticIDs: record.boardIDsKeptFromTrophies ?? [],
            isPro: isPro
        )
    }

    func isUnlocked(_ cosmetic: Cosmetic) -> Bool {
        keptCosmeticIDs.contains(cosmetic.id) || meetsItsRule(cosmetic)
    }

    private func meetsItsRule(_ cosmetic: Cosmetic) -> Bool {
        switch cosmetic.unlock {
        case .always: true
        case .trophy(let id): earnedTrophyIDs.contains(id)
        case .belt(let belt): !belt.outranks(bestBelt)
        case .gift(let number): number <= giftsOpened
        case .farGoal(let id): reachedFarGoalIDs.contains(id)
        case .stars(let needed): pathStars >= needed
        case .bonusStars(let needed): bonusStars >= needed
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
