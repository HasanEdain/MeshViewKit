import Foundation
import Testing
@testable import MeshViewKit

/// How long `STLReaderV1` takes on real files, ASCII or binary: the
/// measurement behind reading binary in hosts and a faster ASCII reader.
/// A spike, run on demand with the files to read, colon-separated:
/// `MESHVIEWKIT_SPIKES=1 MESHVIEWKIT_STL_FILES=a.stl:b.stl swift test --filter ReadSpeedSpike`.
/// It prints each file's best of `runs` reads and asserts only that each reads.
@Suite("Read speed spike", .enabled(if: ProcessInfo.processInfo.environment["MESHVIEWKIT_SPIKES"] == "1"), .serialized)
struct ReadSpeedSpike {

    private static let runs = 5

    @Test func timeEachFile() throws {
        let paths = (ProcessInfo.processInfo.environment["MESHVIEWKIT_STL_FILES"] ?? "").split(separator: ":").map(String.init)
        try #require(!paths.isEmpty, "set MESHVIEWKIT_STL_FILES")
        let clock = ContinuousClock()
        for path in paths {
            let url = URL(filePath: path)
            var best = Duration.seconds(Int64.max)
            var triangles = 0
            for _ in 0 ..< Self.runs {
                let started = clock.now
                let mesh = try STLReaderV1.mesh(contentsOf: url)
                best = min(best, clock.now - started)
                triangles = mesh.triangleCount
            }
            print("read speed spike: \(url.lastPathComponent): \(triangles) triangles, best of \(Self.runs) \(best.milliseconds) ms")
        }
    }
}
