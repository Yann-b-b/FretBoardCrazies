import Foundation
import Testing
@testable import audio_listen

struct AppTabTests {
    @Test func theRailShowsThePathFirstThenTheDrillThenTheToolbox() {
        #expect(ReleaseScope.shippingTabs == [.path, .drill, .toolbox, .progress, .achievements, .tuner, .settings])
    }

    @Test func theAppOpensOnThePathTheFirstTimeAndThenWhereThePlayerLastWas() {
        #expect(AppTab.opening(overridden: nil, lastOpenName: nil) == .path)
        #expect(AppTab.opening(overridden: nil, lastOpenName: AppTab.tuner.rawValue) == .tuner)
        #expect(AppTab.opening(overridden: nil, lastOpenName: AppTab.chords.rawValue) == .path)
        #expect(AppTab.opening(overridden: nil, lastOpenName: "gone") == .path)
        #expect(AppTab.opening(overridden: .drill, lastOpenName: AppTab.tuner.rawValue) == .drill)
    }

    @Test func theLastOpenTabSurvivesARelaunch() {
        let defaults = UserDefaults(suiteName: "AppTabTests-\(UUID().uuidString)")!
        #expect(LastOpenTabStore(defaults: defaults).load() == nil)
        LastOpenTabStore(defaults: defaults).save(AppTab.progress.rawValue)
        #expect(LastOpenTabStore(defaults: defaults).load() == "progress")
    }

    @Test func chordScreensAreBuiltButNotShipped() {
        #expect(!ReleaseScope.shippingTabs.contains(.chords))
        #expect(!ReleaseScope.shippingTabs.contains(.suggest))
    }

    @Test func shippingTabsAreOrderedAsTheyAppearInTheCatalog() {
        let catalogOrder = AppTab.allCases.filter(ReleaseScope.shippingTabs.contains)
        #expect(ReleaseScope.shippingTabs == catalogOrder)
    }

    @Test func everyTabHasATitleAndASymbol() {
        for tab in AppTab.allCases {
            #expect(!tab.title.isEmpty)
            #expect(!tab.systemImage.isEmpty)
        }
    }

    @Test func titlesAreDistinct() {
        let titles = Set(AppTab.allCases.map(\.title))
        #expect(titles.count == AppTab.allCases.count)
    }
}
