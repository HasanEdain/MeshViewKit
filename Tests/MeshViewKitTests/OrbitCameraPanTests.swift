import CoreGraphics
import simd
import Testing
@testable import MeshViewKit

/// Panning moves the point the camera turns about, so the content under
/// the fingers moves exactly as far as they do; nothing else forgets it.
@Suite("Orbit camera — pan")
struct OrbitCameraPanTests {

    private static let size = CGSize(width: 400, height: 300)
    private static let tolerance = 1e-9

    /// A point on the target's plane moves on screen by the pan's points.
    @Test(arguments: [OrbitCamera.home, .alongX, .alongZ, OrbitCamera(yaw: 2, pitch: -1, zoom: 3)])
    func contentAtTheTargetMovesByThePan(_ camera: OrbitCamera) throws {
        let point = camera.target + camera.right * 0.2 + camera.up * 0.1
        let before = try #require(camera.project(point, viewSize: Self.size))
        let after = try #require(camera.panned(by: SIMD2(30, -12), viewHeight: Self.size.height).project(point, viewSize: Self.size))
        #expect(abs(after.x - before.x - 30) < Self.tolerance)
        #expect(abs(after.y - before.y + 12) < Self.tolerance)
    }

    @Test func aPanKeepsTheAnglesAndZoom() {
        let panned = OrbitCamera(yaw: 1, pitch: 0.5, zoom: 2).panned(by: SIMD2(10, 10), viewHeight: 300)
        #expect(panned.yaw == 1 && panned.pitch == 0.5 && panned.zoom == 2)
        #expect(panned.target != .zero)
    }

    @Test func turningAndZoomingKeepTheTarget() {
        let panned = OrbitCamera.home.panned(by: SIMD2(40, 0), viewHeight: 300)
        #expect(panned.dragged(by: SIMD2(15, 5)).target == panned.target)
        #expect(panned.zoomed(by: 2).target == panned.target)
        #expect(panned.zoom(from: 1, magnifiedBy: 1.5).target == panned.target)
    }

    @Test func centringBringsTheTargetBackAndKeepsTheRest() {
        let panned = OrbitCamera(yaw: 1, pitch: 0.2, zoom: 3).panned(by: SIMD2(40, 25), viewHeight: 300)
        let centred = panned.centred
        #expect(centred.target == .zero && centred.yaw == 1 && centred.zoom == 3)
    }

    /// The camera orbits its target, not the origin.
    @Test func theCameraStandsOffItsTarget() {
        let panned = OrbitCamera.home.panned(by: SIMD2(20, 20), viewHeight: 300)
        #expect(abs(length(panned.position - panned.target) - panned.distance) < Self.tolerance)
        #expect(panned.project(panned.target, viewSize: Self.size).map { abs($0.x - 200) < 1e-6 && abs($0.y - 150) < 1e-6 } == true)
    }

    @Test(arguments: [SIMD2<Double>(.nan, 0), SIMD2(0, .infinity)])
    func aDeltaThatIsntANumberChangesNothing(_ delta: SIMD2<Double>) {
        #expect(OrbitCamera.home.panned(by: delta, viewHeight: 300) == .home)
    }

    @Test(arguments: [0.0, -10, .nan])
    func aViewWithNoHeightChangesNothing(_ height: Double) {
        #expect(OrbitCamera.home.panned(by: SIMD2(10, 10), viewHeight: height) == .home)
    }

    @Test func noPanIsNoChange() {
        #expect(OrbitCamera.home.panned(by: .zero, viewHeight: 300) == .home)
    }
}

/// The axes follow a long pan, measured from the target, but a short one
/// doesn't rebuild them.
@Suite("Axes — after a pan")
struct AxesPanTests {

    private static let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))

    private func inputs(target: SIMD3<Double>) -> AxesInputs {
        var camera = OrbitCamera.home
        camera.target = target
        return AxesInputs(mesh: Self.box, camera: camera, viewHeight: 360, style: .standard)
    }

    @Test func aShortPanDoesntChangeTheAxesInputs() {
        let still = AxesInputs(mesh: Self.box, camera: .home, viewHeight: 360, style: .standard)
        let nudged = inputs(target: SIMD3(0.1, 0, 0))
        #expect(still == nudged)
    }

    @Test func aLongPanMovesTheFocus() {
        let distance = OrbitCamera.home.distance
        let moved = inputs(target: SIMD3(distance * 2, 0, 0))
        #expect(moved.focus.x == distance * 2)
    }

    @Test(arguments: [SIMD3<Double>(.nan, 0, 0), SIMD3(.infinity, 0, 0)])
    func aTargetThatIsntANumberFocusesTheCentre(_ target: SIMD3<Double>) {
        #expect(inputs(target: target).focus == .zero)
    }

    /// Far along X, the X axis still reaches the view: its pieces lie within
    /// reach of the new focus, not the old one.
    @Test func theAxesReachAroundAFarTarget() throws {
        let far = SIMD3(OrbitCamera.home.distance * 5, 0, 0)
        var camera = OrbitCamera.home
        camera.target = far
        let layout = try #require(AxesLayout(placement: ModelPlacement(Self.box), camera: camera, viewHeight: 360))
        let segments = layout.segments(.standard)
        #expect(!segments.isEmpty)
        for segment in segments {
            #expect(length((segment.start + segment.end) / 2 - far) < layout.reach)
        }
    }
}
