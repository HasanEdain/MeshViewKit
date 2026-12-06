import simd
import Testing
@testable import MeshViewKit

@Suite("Near clip plane")
struct NearClipPlaneTests {

    private static let tolerance = 1e-9

    /// Looking down from +Z, so depth runs along −Z: the plane stands at
    /// half the camera's distance above the target.
    private static let camera = OrbitCamera.alongZ
    private static let plane = NearClipPlane(camera: camera)
    private static let planeZ = camera.distance * (1 - NearClipPlane.depthPerCameraDistance)

    private func segment(fromZ start: Double, toZ end: Double) -> AxesSegment {
        AxesSegment(start: SIMD3(0.1, 0, start), end: SIMD3(0.1, 0, end), width: 0.01, part: .axes, band: 2)
    }

    @Test func thePlaneStandsHalfwayToTheTarget() {
        #expect(abs(Self.camera.depth(of: Self.plane.point) - Self.camera.distance / 2) < Self.tolerance)
        #expect(Self.plane.keeps(Self.camera.target))
        #expect(!Self.plane.keeps(Self.camera.position))
    }

    @Test func aPointOnThePlaneIsKept() {
        #expect(Self.plane.keeps(Self.plane.point))
    }

    @Test func aSegmentBeyondThePlaneIsUnchanged() {
        let whole = segment(fromZ: -10, toZ: Self.planeZ - 0.1)
        #expect(Self.plane.clipped(whole) == whole)
    }

    @Test func aSegmentOnTheCamerasSideIsDropped() {
        #expect(Self.plane.clipped(segment(fromZ: Self.planeZ + 0.1, toZ: Self.camera.distance * 3)) == nil)
    }

    /// Crossing the plane either way, it is cut there and keeps its far end,
    /// its width, part and band.
    @Test(arguments: [false, true])
    func aSegmentCrossingThePlaneIsCutAtIt(_ reversed: Bool) throws {
        let far = -2.0, near = Self.camera.distance * 3
        let crossing = reversed ? segment(fromZ: near, toZ: far) : segment(fromZ: far, toZ: near)
        let cut = try #require(Self.plane.clipped(crossing))
        let ends = [cut.start.z, cut.end.z].sorted()
        #expect(abs(ends[0] - far) < Self.tolerance)
        #expect(abs(ends[1] - Self.planeZ) < Self.tolerance)
        #expect(cut.start.x == 0.1 && cut.end.x == 0.1)
        #expect(cut.width == crossing.width && cut.part == crossing.part && cut.band == crossing.band)
    }

    /// A segment lying in the plane's own direction, beside it, is kept whole.
    @Test func aSegmentAlongThePlaneIsKeptWhole() {
        let along = AxesSegment(start: SIMD3(-1, 0, 0), end: SIMD3(1, 0, 0), width: 0.01, part: .grid, band: 0)
        #expect(Self.plane.clipped(along) == along)
    }
}
