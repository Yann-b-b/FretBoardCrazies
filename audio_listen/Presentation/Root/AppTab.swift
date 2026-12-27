enum AppTab: String, CaseIterable, Identifiable {
    case path
    case drill
    case toolbox
    case chords
    case suggest
    case progress
    case achievements
    case tuner
    case settings

    var id: Self { self }

    var title: String {
        switch self {
        case .drill: "Drill"
        case .path: "Path"
        case .toolbox: "Toolbox"
        case .chords: "Chords"
        case .suggest: "Suggest"
        case .progress: "Progress"
        case .achievements: "Collection"
        case .tuner: "Tuner"
        case .settings: "Settings"
        }
    }

    var systemImage: String {
        switch self {
        case .drill: "guitars.fill"
        case .path: "map.fill"
        case .toolbox: "wrench.and.screwdriver.fill"
        case .chords: "pianokeys"
        case .suggest: "wand.and.stars"
        case .progress: "chart.bar.fill"
        case .achievements: "trophy.fill"
        case .tuner: "tuningfork"
        case .settings: "gearshape.fill"
        }
    }
}

extension AppTab {
    static let firstLaunch = AppTab.path

    static func opening(overridden: AppTab?, lastOpenName: String?) -> AppTab {
        if let overridden { return overridden }
        guard let lastOpen = lastOpenName.flatMap(AppTab.init(rawValue:)), ReleaseScope.shippingTabs.contains(lastOpen) else {
            return firstLaunch
        }
        return lastOpen
    }
}

enum ReleaseScope {
    static let shippingTabs: [AppTab] = [.path, .drill, .toolbox, .progress, .achievements, .tuner, .settings]
    static let pathPassRule = PathPassRule.learnThenStars
}
