import AVFoundation
import AppKit

enum VideoToolError: Error, CustomStringConvertible {
    case usage
    case noVideoTrack(String)
    case exportFailed(String)
    case stillFailed(String)

    var description: String {
        switch self {
        case .usage: "usage: video_tool.swift upright <in.mp4> <out.mp4> | stills <in.mp4> <out-dir> <seconds>..."
        case .noVideoTrack(let path): "\(path) has no video track"
        case .exportFailed(let reason): "export failed: \(reason)"
        case .stillFailed(let reason): "still failed: \(reason)"
        }
    }
}

let landscapeQuarterTurn = -CGFloat.pi / 2
let stillTolerance = CMTime(seconds: 0.5, preferredTimescale: 600)

func upright(from source: URL, to target: URL) async throws -> Double {
    let asset = AVURLAsset(url: source)
    guard let track = try await asset.loadTracks(withMediaType: .video).first else {
        throw VideoToolError.noVideoTrack(source.path)
    }
    let duration = try await asset.load(.duration)
    let size = try await track.load(.naturalSize)
    let composition = AVMutableComposition()
    guard let turned = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        throw VideoToolError.exportFailed("could not add a track")
    }
    try turned.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: track, at: .zero)
    let instruction = AVMutableVideoCompositionInstruction()
    instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
    let layer = AVMutableVideoCompositionLayerInstruction(assetTrack: turned)
    layer.setTransform(CGAffineTransform(translationX: 0, y: size.width).rotated(by: landscapeQuarterTurn), at: .zero)
    instruction.layerInstructions = [layer]
    let videoComposition = AVMutableVideoComposition()
    videoComposition.renderSize = CGSize(width: size.height, height: size.width)
    videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
    videoComposition.instructions = [instruction]
    guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPreset1920x1080) else {
        throw VideoToolError.exportFailed("no export session")
    }
    export.videoComposition = videoComposition
    try await export.export(to: target, as: .mp4)
    guard let exportedTrack = try await AVURLAsset(url: target).loadTracks(withMediaType: .video).first else {
        throw VideoToolError.noVideoTrack(target.path)
    }
    return try await exportedTrack.load(.timeRange).duration.seconds
}

func stills(from source: URL, into directory: URL, at seconds: [Double]) async throws {
    let generator = AVAssetImageGenerator(asset: AVURLAsset(url: source))
    generator.appliesPreferredTrackTransform = true
    generator.requestedTimeToleranceBefore = stillTolerance
    generator.requestedTimeToleranceAfter = stillTolerance
    for second in seconds {
        let image = try await generator.image(at: CMTime(seconds: second, preferredTimescale: 600)).image
        let bitmap = NSBitmapImageRep(cgImage: image)
        guard let jpeg = bitmap.representation(using: .jpeg, properties: [.compressionFactor: 0.8]) else {
            throw VideoToolError.stillFailed("could not encode the frame at \(second) s")
        }
        try jpeg.write(to: directory.appendingPathComponent(String(format: "at-%04.1fs.jpg", second)))
    }
}

let arguments = Array(CommandLine.arguments.dropFirst())
do {
    guard let command = arguments.first, arguments.count >= 3 else { throw VideoToolError.usage }
    let source = URL(fileURLWithPath: arguments[1])
    let target = URL(fileURLWithPath: arguments[2])
    switch command {
    case "upright":
        print(try await upright(from: source, to: target))
    case "stills":
        try await stills(from: source, into: target, at: arguments.dropFirst(3).compactMap(Double.init))
    default:
        throw VideoToolError.usage
    }
} catch {
    FileHandle.standardError.write(Data("\(error)\n".utf8))
    exit(1)
}
