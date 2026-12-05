import Foundation
import RealityKit
import Testing
@testable import MeshViewKit

/// What hiding labels behind the model costs: building the model's
/// collision shape (once per mesh, in the background) and one frame's ray
/// casts (every frame the camera moves). A spike, run on demand with
/// `MESHVIEWKIT_SPIKES=1 swift test --filter OcclusionSpike`; it prints its
/// timings and asserts only that the casts answer.
@Suite("Occlusion spike", .enabled(if: ProcessInfo.processInfo.environment["MESHVIEWKIT_SPIKES"] == "1"), .serialized)
@MainActor
struct OcclusionSpike {

    /// Labels a crowded frame might test.
    private static let labelCount = 100
    /// How often the main-actor ticker counts during the build.
    private static let tickMilliseconds = 10

    @Test(arguments: [10_000, 200_000, 1_000_000])
    func costOfHidingLabels(triangles: Int) async throws {
        let mesh = Self.wavySheet(triangles: triangles)
        let data = mesh.renderData
        var descriptor = MeshDescriptor(name: "spike")
        descriptor.positions = MeshBuffers.Positions(data.positions)
        descriptor.primitives = .triangles(data.indices)
        let resource = try MeshResource.generate(from: [descriptor])

        let clock = ContinuousClock()
        var shape: ShapeResource?
        // A main-actor ticker running beside the build shows whether the
        // build leaves the main thread free: blocked, it barely ticks.
        var ticks = 0
        var longestGap = Duration.zero
        var lastTick = clock.now
        let ticker = Task { @MainActor in
            while !Task.isCancelled {
                ticks += 1
                let now = clock.now
                longestGap = max(longestGap, now - lastTick)
                lastTick = now
                try? await Task.sleep(for: .milliseconds(Self.tickMilliseconds))
            }
        }
        let build = try await clock.measure { shape = try await ShapeResource.generateStaticMesh(from: resource) }
        ticker.cancel()
        longestGap = max(longestGap, clock.now - lastTick)            // the stall after the last tick counts too
        let expectedTicks = Int(build / .milliseconds(Self.tickMilliseconds))

        let renderer = try RealityRenderer()
        let entity = ModelEntity(mesh: resource)
        entity.components.set(CollisionComponent(shapes: [try #require(shape)]))
        renderer.entities.append(entity)
        let scene = try #require(entity.scene)

        let camera = OrbitCamera.alongZ
        let targets = (0 ..< Self.labelCount).map { index in
            let angle = Double(index) / Double(Self.labelCount) * 2 * .pi
            return SIMD3(cos(angle) * 0.8, sin(angle) * 0.8, -0.5)       // below the sheet, so most rays hit
        }
        var hits = 0
        let cast = clock.measure {
            for target in targets {
                guard let ray = camera.occlusionRay(to: target) else { continue }
                if !scene.raycast(from: SIMD3<Float>(ray.from), to: SIMD3<Float>(ray.to), query: .any, relativeTo: nil).isEmpty { hits += 1 }
            }
        }
        print("occlusion spike: \(triangles) triangles: shape built in \(build) (main actor ticked \(ticks) of ~\(expectedTicks), longest stall \(longestGap)), \(Self.labelCount) casts in \(cast), \(hits) hit")
        #expect(hits > 0)
    }

    /// A rippled square sheet in the unit disc's span, about `triangles` triangles.
    private static func wavySheet(triangles: Int) -> MeshV1 {
        let side = max(1, Int((Double(triangles) / 2).squareRoot()))
        func point(_ i: Int, _ j: Int) -> SIMD3<Double> {
            let x = Double(i) / Double(side) * 1.4 - 0.7, y = Double(j) / Double(side) * 1.4 - 0.7
            return SIMD3(x, y, 0.05 * sin(x * 20) * cos(y * 20))
        }
        var list: [TriangleV1] = []
        list.reserveCapacity(side * side * 2)
        for i in 0 ..< side {
            for j in 0 ..< side {
                list.append(TriangleV1(point(i, j), point(i + 1, j), point(i + 1, j + 1)))
                list.append(TriangleV1(point(i, j), point(i + 1, j + 1), point(i, j + 1)))
            }
        }
        return MeshV1(triangles: list)
    }
}
