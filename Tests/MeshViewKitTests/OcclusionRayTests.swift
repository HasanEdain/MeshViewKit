import simd
import Testing
@testable import MeshViewKit

@Suite("Occlusion ray")
struct OcclusionRayTests {

    private static let tolerance = 1e-12

    @Test func theRayStartsAtTheCamera() throws {
        let ray = try #require(OrbitCamera.home.occlusionRay(to: .zero))
        #expect(length(ray.from - OrbitCamera.home.position) < Self.tolerance)
    }

    /// A tick on the model's own surface isn't hidden by the face it sits on.
    @Test func theRayStopsTheClearanceShortOfThePoint() throws {
        let point = SIMD3(0.3, -0.2, 0.4)
        let ray = try #require(OrbitCamera.home.occlusionRay(to: point))
        #expect(abs(length(point - ray.to) - OrbitCamera.occlusionClearance) < Self.tolerance)
        #expect(length(ray.to - ray.from) < length(point - ray.from))
    }

    @Test func theRayPointsAtThePoint() throws {
        let point = SIMD3(0.5, 0.5, -0.5)
        let ray = try #require(OrbitCamera.alongY.occlusionRay(to: point))
        #expect(length(cross(ray.to - ray.from, point - ray.from)) < 1e-9)
    }

    @Test func aPointAtTheCameraHasNoRay() {
        #expect(OrbitCamera.home.occlusionRay(to: OrbitCamera.home.position) == nil)
    }

    @Test func aPointWithinTheClearanceHasNoRay() {
        let point = OrbitCamera.home.position + SIMD3(OrbitCamera.occlusionClearance / 2, 0, 0)
        #expect(OrbitCamera.home.occlusionRay(to: point) == nil)
    }

    @Test(arguments: [SIMD3<Double>(.infinity, 0, 0), SIMD3(.nan, 0, 0)])
    func aPointThatIsntOneHasNoRay(_ point: SIMD3<Double>) {
        #expect(OrbitCamera.home.occlusionRay(to: point) == nil)
    }
}
