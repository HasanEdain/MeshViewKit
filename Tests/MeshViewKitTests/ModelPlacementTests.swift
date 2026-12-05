import simd
import Testing
@testable import MeshViewKit

@Suite("Model placement")
struct ModelPlacementTests {

    private static let tolerance = 1e-12

    /// A mesh spanning (10, 20, 30) to (14, 23, 30): its box is 4 × 3 × 0,
    /// so its fitting radius is 2.5, and the model's origin lies far outside it.
    private static let offCenter = MeshV1(triangles: [
        TriangleV1(SIMD3(10, 20, 30), SIMD3(14, 20, 30), SIMD3(14, 23, 30)),
    ])

    @Test func theBoxsCenterLandsAtTheViewsOrigin() {
        let placement = ModelPlacement(Self.offCenter)
        #expect(length(placement.viewPoint(SIMD3(12, 21.5, 30))) < Self.tolerance)
    }

    @Test func theBoxsCornersLandOnTheUnitSphere() {
        let placement = ModelPlacement(Self.offCenter)
        #expect(abs(length(placement.viewPoint(SIMD3(14, 23, 30))) - 1) < Self.tolerance)
        #expect(placement.radius == 2.5)
        #expect(placement.scale == 0.4)
    }

    @Test func theModelsOriginMovesAndScalesWithIt() {
        let origin = ModelPlacement(Self.offCenter).viewPoint(.zero)
        #expect(length(origin - SIMD3(-12, -21.5, -30) * 0.4) < Self.tolerance)
    }

    @Test func anEmptyMeshIsPlacedAsIs() {
        let placement = ModelPlacement(MeshV1())
        #expect(placement.viewPoint(SIMD3(1, 2, 3)) == SIMD3(1, 2, 3))
    }

    @Test func aMeshWithNoExtentIsMovedButNotScaled() {
        let point = MeshV1(triangles: [TriangleV1(SIMD3(5, 5, 5), SIMD3(5, 5, 5), SIMD3(5, 5, 5))])
        let placement = ModelPlacement(point)
        #expect(placement.scale == 1)
        #expect(placement.viewPoint(SIMD3(6, 5, 5)) == SIMD3(1, 0, 0))
    }
}
