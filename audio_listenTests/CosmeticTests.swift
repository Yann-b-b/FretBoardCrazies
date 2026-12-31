import Foundation
import Testing
@testable import audio_listen
#if canImport(UIKit)
import UIKit
#endif

struct CosmeticTests {
    private let nothing = CollectionAccess(earnedTrophyIDs: [], bestBelt: .white, giftsOpened: 0, isPro: false)

    private func gifts(_ cosmetics: [Cosmetic]) -> [Int] {
        cosmetics.compactMap { cosmetic in
            if case .gift(let number) = cosmetic.unlock { return number }
            return nil
        }
    }

    @Test func idsAreDistinctAndEverySlotHasAFreeDefault() {
        #expect(Set(Cosmetics.all.map(\.id)).count == Cosmetics.all.count)
        for slot in CosmeticSlot.allCases {
            let fallback = Cosmetics.defaultOption(for: slot)
            #expect(fallback.slot == slot)
            #expect(fallback.unlock == .always)
            #expect(Cosmetics.options(for: slot).contains(fallback))
        }
    }

    @Test func aNewFreePlayerHasExactlyTheDefaults() {
        let unlocked = Cosmetics.all.filter(nothing.isUnlocked)
        #expect(Set(unlocked.map(\.id)) == Set(CosmeticSlot.allCases.map { Cosmetics.defaultOption(for: $0).id }))
        #expect(nothing.earnedIDs().isEmpty)
    }

    @Test func everyTrophyUnlocksOneMarkerOrFlameExceptTheSixThatOnceUnlockedBoards() {
        let onceUnlockedABoard = Set(Cosmetics.trophyThatOnceUnlockedBoard.values)
        #expect(onceUnlockedABoard.count == 6)
        for trophy in Achievements.all {
            let rewards = Cosmetics.all.filter { $0.unlock == .trophy(trophy.id) }
            #expect(rewards.count == (onceUnlockedABoard.contains(trophy.id) ? 0 : 1), "\(trophy.id)")
            #expect(rewards.allSatisfy { $0.slot == .marker || $0.slot == .flame })
        }
    }

    @Test func everyBeltAboveWhiteUnlocksExactlyOneOutfitForTheCompanion() {
        for belt in Belt.allCases where belt != .white {
            let outfits = Cosmetics.all.filter { $0.unlock == .belt(belt) }
            #expect(outfits.count == 1, "\(belt)")
            #expect(outfits.allSatisfy { CosmeticSlot.companionWardrobe.contains($0.slot) })
        }
        #expect(Cosmetics.unlocked(by: Belt.white) == nil)
    }

    @Test func giftsAreNumberedWithoutGapsAndAreAllForTheCompanion() {
        #expect(gifts(Cosmetics.all).sorted() == Array(1...Gifts.outfitCount))
        for number in 1...Gifts.outfitCount {
            #expect(Cosmetics.gift(number: number).map { CosmeticSlot.companionWardrobe.contains($0.slot) } == true)
        }
    }

    @Test func proHoldsOneBoardOneFlameAndASmallSetForTheCompanion() {
        let pro = Cosmetics.all.filter { $0.unlock == .pro }
        #expect(pro.count { $0.slot == .fretboard } == 1)
        #expect(pro.count { $0.slot == .flame } == 1)
        #expect(pro.count { $0.slot == .marker } == 0)
        #expect(pro.count { CosmeticSlot.companionWardrobe.contains($0.slot) } == 3)
    }

    @Test func thereAreMoreDrillLooksThanTheFirstRoundOffered() {
        #expect(Cosmetics.options(for: .fretboard).count > 5)
        #expect(Cosmetics.options(for: .marker).count > 4)
        #expect(Cosmetics.options(for: .flame).count > 4)
    }

    @Test func accessFollowsTrophiesBeltsGiftsAndPro() {
        let access = CollectionAccess(earnedTrophyIDs: [Achievements.twentyFiveStreak.id], bestBelt: .green, giftsOpened: 2, isPro: false)
        #expect(access.isUnlocked(Cosmetics.blueFlame))
        #expect(!access.isUnlocked(Cosmetics.roseFlame))
        #expect(access.isUnlocked(Cosmetics.beanie))
        #expect(access.isUnlocked(Cosmetics.headphones))
        #expect(!access.isUnlocked(Cosmetics.scarf))
        #expect(access.isUnlocked(Cosmetics.tealFeathers))
        #expect(access.isUnlocked(Cosmetics.daisy))
        #expect(!access.isUnlocked(Cosmetics.roseFeathers))
        #expect(!access.isUnlocked(Cosmetics.crown))
        #expect(CollectionAccess(earnedTrophyIDs: [], bestBelt: .white, giftsOpened: 0, isPro: true).isUnlocked(Cosmetics.crown))
    }

    @Test func accessIsReadFromThePlayerRecord() {
        var record = PlayerRecord.none
        record.bestCombo = 12
        record.bestBeltRank = Belt.yellow.rawValue
        record.questsCompleted = 3
        record.finishedPathInstrumentIDs = ["guitar"]
        let access = CollectionAccess(record: record, pathStars: 0, bonusStars: 0, isPro: false)
        #expect(access.earnedIDs() == [Cosmetics.roseMarker.id, Cosmetics.beanie.id, Cosmetics.tealFeathers.id, Cosmetics.explorerHat.id])
    }

    @Test func bonusStarsOpenTheirOwnFeathersAndPathStarsDoNot() {
        let none = CollectionAccess(record: .none, pathStars: 60, bonusStars: 1, isPro: false)
        let some = CollectionAccess(record: .none, pathStars: 0, bonusStars: 6, isPro: false)
        #expect(!none.isUnlocked(Cosmetics.emberFeathers))
        #expect(some.isUnlocked(Cosmetics.emberFeathers))
        #expect(some.isUnlocked(Cosmetics.sandFeathers))
        #expect(!some.isUnlocked(Cosmetics.mossFeathers))
        #expect(!some.isUnlocked(Cosmetics.maple))
    }

    @Test func aRiseInBonusStarsNamesOnlyTheFeathersItCrosses() {
        #expect(Cosmetics.unlocked(byBonusStarsRisingFrom: 0, to: 1).isEmpty)
        #expect(Cosmetics.unlocked(byBonusStarsRisingFrom: 1, to: 6) == [Cosmetics.emberFeathers, Cosmetics.sandFeathers])
        #expect(Cosmetics.unlocked(byBonusStarsRisingFrom: 6, to: 7).isEmpty)
    }

    @Test func theWardrobeKeepsBonusFeathersApartFromTheOthers() {
        let bonus = Cosmetics.options(for: .feathers, boughtWithBonusStars: true)
        #expect(bonus == [
            Cosmetics.emberFeathers, Cosmetics.sandFeathers, Cosmetics.mossFeathers, Cosmetics.cocoaFeathers,
            Cosmetics.lagoonFeathers, Cosmetics.wineFeathers, Cosmetics.plumFeathers, Cosmetics.inkFeathers
        ])
        #expect(Cosmetics.options(for: .feathers, boughtWithBonusStars: false).allSatisfy { !$0.isBoughtWithBonusStars })
        #expect(Cosmetics.options(for: .hat, boughtWithBonusStars: true).isEmpty)
    }

    @Test func aChoiceThatIsNoLongerUnlockedFallsBackToTheDefaultButIsRemembered() {
        var selection = StyleSelection()
        selection.choose(Cosmetics.midnight)
        selection.choose(Cosmetics.crown)
        #expect(selection.active(.fretboard, access: nothing) == Cosmetics.rosewood)
        #expect(selection.active(.hat, access: nothing) == Cosmetics.noHat)
        let pro = CollectionAccess(earnedTrophyIDs: [], bestBelt: .white, giftsOpened: 0, isPro: true)
        #expect(selection.active(.fretboard, access: pro) == Cosmetics.midnight)
        #expect(selection.active(.hat, access: pro) == Cosmetics.crown)
    }

    @Test func selectionSurvivesAStoreRoundTrip() {
        let suiteName = "CosmeticTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        var selection = StyleSelection()
        selection.choose(Cosmetics.maple)
        selection.choose(Cosmetics.scarf)
        StyleSelectionStore(defaults: defaults).save(selection)
        #expect(StyleSelectionStore(defaults: defaults).load() == selection)
    }

    @Test func seenUnlocksAccumulate() {
        let suiteName = "CosmeticTests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        let store = SeenUnlocksStore(defaults: defaults)
        store.markSeen(["a"])
        store.markSeen(["b"])
        #expect(store.seenIDs() == ["a", "b"])
    }

    @Test func trophiesAreOneSetOfEighteenInFourGroupsWithDistinctSprites() {
        #expect(Achievements.all.count == 18)
        #expect(Set(Achievements.all.map(\.id)).count == 18)
        #expect(Set(Achievements.all.map(\.spriteName)).count == 18)
        #expect(TrophyGroup.allCases.flatMap(Achievements.trophies).map(\.id) == Achievements.all.map(\.id))
        for group in TrophyGroup.allCases {
            let goals = Achievements.trophies(in: group).filter { $0.id != Achievements.hundredInADay.id }.map(\.goal)
            #expect(goals.count >= 3)
        }
    }

    @Test func trophyIsEarnedAtItsGoalAndProgressIsCappedThere() {
        var record = PlayerRecord.none
        record.bestCombo = 49
        #expect(!Achievements.fiftyStreak.isEarned(in: record))
        #expect(Achievements.fiftyStreak.reached(in: record) == 49)
        record.bestCombo = 63
        #expect(Achievements.fiftyStreak.isEarned(in: record))
        #expect(Achievements.fiftyStreak.reached(in: record) == 50)
        #expect(Achievements.earnedIDs(in: record).contains(Achievements.tenStreak.id))
    }

    @Test func companionWearsWhatIsChosenAndNothingForTheEmptyOptions() {
        let look = CompanionLook(wearing: [Cosmetics.tealFeathers, Cosmetics.beanie, Cosmetics.noGlasses, Cosmetics.scarf])
        #expect(look.bodyAsset == "companion-body-teal")
        #expect(look.accessoryAssets == ["companion-neck-scarf", "companion-hat-beanie"])
        #expect(look.edgeAssets == ["companion-body-edge", "companion-neck-scarf-edge", "companion-hat-beanie-edge"])
        #expect(CompanionLook.plain.bodyAsset == "companion-body-orange")
        #expect(CompanionLook.plain.accessoryAssets.isEmpty)
    }

    #if canImport(UIKit)
    @Test func everySpriteTheCollectionNamesIsInTheAssetCatalogue() {
        var names = CompanionExpression.allCases.map(\.assetName) + [CompanionLook.silhouetteAsset, "gift-box"]
        names += Achievements.all.map(\.spriteName) + ["keepsake-feather", "path-stage-done", "path-stage-current", "path-stage-open", "path-stage-locked"]
        names += Instruments.all.map { "instrument-\($0.id)" }
        for cosmetic in Cosmetics.all {
            switch cosmetic.slot {
            case .feathers:
                names += [CompanionLook.assetName(for: cosmetic)].compactMap(\.self)
            case .hat, .glasses, .neck:
                names += [CompanionLook.assetName(for: cosmetic)].compactMap(\.self).flatMap { [$0, "\($0)-edge"] }
            case .flame:
                names += [FlameSize.small, .large].compactMap { FlameLook.look(for: cosmetic)?.assetName(for: $0) }
            case .fretboard:
                #expect(FretboardLook.look(for: cosmetic) != nil, "\(cosmetic.id)")
            case .marker:
                #expect(MarkerLook.look(for: cosmetic) != nil, "\(cosmetic.id)")
            }
        }
        for name in names {
            #expect(UIImage(named: name) != nil, "\(name)")
        }
    }
    #endif
}
