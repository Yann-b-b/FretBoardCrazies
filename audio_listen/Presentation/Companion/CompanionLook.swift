import Foundation

enum CompanionExpression: String, CaseIterable {
    case idle, cheer, oops, wink

    var assetName: String { "companion-face-\(rawValue)" }
}

struct CompanionLook: Equatable {
    static let name = "Riff"
    static let silhouetteAsset = "companion-body-edge"
    static let plain = CompanionLook(wearing: [])

    let bodyAsset: String
    let accessoryAssets: [String]

    var edgeAssets: [String] { [Self.silhouetteAsset] + accessoryAssets.map { "\($0)-edge" } }

    init(wearing cosmetics: [Cosmetic]) {
        let feathers = cosmetics.first { $0.slot == .feathers } ?? Cosmetics.orangeFeathers
        bodyAsset = Self.assetName(for: feathers) ?? "companion-body-orange"
        accessoryAssets = [CosmeticSlot.glasses, .neck, .hat].compactMap { slot in
            cosmetics.first { $0.slot == slot }.flatMap(Self.assetName)
        }
    }

    static func assetName(for cosmetic: Cosmetic) -> String? {
        guard cosmetic != Cosmetics.defaultOption(for: cosmetic.slot) || cosmetic.slot == .feathers else { return nil }
        let piece = cosmetic.id.split(separator: "-").dropFirst().joined(separator: "-")
        switch cosmetic.slot {
        case .feathers: return "companion-body-\(piece)"
        case .hat, .glasses, .neck: return "companion-\(cosmetic.slot.rawValue)-\(piece)"
        case .fretboard, .marker, .flame: return nil
        }
    }
}
