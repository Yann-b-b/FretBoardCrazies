import Foundation

struct PathBonusRun: Identifiable {
    let id = UUID()
    let stop: PathBonusStop
    let mode: PathBonusMode
    let title: String
    let detail: String
}
