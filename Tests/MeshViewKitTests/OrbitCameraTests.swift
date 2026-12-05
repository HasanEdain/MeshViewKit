import simd
import Testing
@testable import MeshViewKit

@Suite("Orbit camera")
struct OrbitCameraTests {

    private static let tolerance = 1e-9

    private func near(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> Bool {
        length(a - b) < Self.tolerance
    }

    // MARK: The axis views are exact

    @Test func alongXStandsOnPlusXWithYRightAndZUp() {
        let camera = OrbitCamera.alongX
        #expect(near(camera.direction, SIMD3(1, 0, 0)))
        #expect(near(camera.right, SIMD3(0, 1, 0)))
        #expect(near(camera.up, SIMD3(0, 0, 1)))
    }

    @Test func alongYStandsInFrontWithXRightAndZUp() {
        let camera = OrbitCamera.alongY
        #expect(near(camera.direction, SIMD3(0, -1, 0)))
        #expect(near(camera.right, SIMD3(1, 0, 0)))
        #expect(near(camera.up, SIMD3(0, 0, 1)))
    }

    @Test func alongZLooksDownWithXRightAndYUp() {
        let camera = OrbitCamera.alongZ
        #expect(near(camera.direction, SIMD3(0, 0, 1)))
        #expect(near(camera.right, SIMD3(1, 0, 0)))
        #expect(near(camera.up, SIMD3(0, 1, 0)))
    }

    @Test func homeLooksFromFrontRightAndAbove() {
        let direction = OrbitCamera.home.direction
        #expect(direction.x > 0 && direction.y < 0 && direction.z > 0)
    }

    // MARK: The camera's frame

    @Test(arguments: [OrbitCamera.home, .alongX, .alongY, .alongZ, OrbitCamera(yaw: -2, pitch: -.pi / 2, zoom: 3)])
    func theRotationTurnsTheCamerasAxesOntoTheView(_ camera: OrbitCamera) {
        // RealityKit's camera looks down its −Z with +Y up.
        #expect(near(camera.rotation.act(SIMD3(0, 0, -1)), -camera.direction))
        #expect(near(camera.rotation.act(SIMD3(0, 1, 0)), camera.up))
        #expect(near(camera.rotation.act(SIMD3(1, 0, 0)), camera.right))
        #expect(abs(length(camera.up) - 1) < Self.tolerance)
    }

    @Test func theCameraSitsOnItsDirectionAtItsDistance() {
        let camera = OrbitCamera.home
        #expect(near(camera.position, camera.direction * camera.distance))
    }

    /// A unit sphere at the fitted distance fills the view's height with the margin to spare.
    @Test func atZoomOneTheUnitSphereFitsTheView() {
        let halfAngle = OrbitCamera.fieldOfViewDegrees * .pi / 180 / 2
        #expect(abs(asin(1 / OrbitCamera.home.distance) - asin(sin(halfAngle) / OrbitCamera.fitMargin)) < Self.tolerance)
        #expect(OrbitCamera.home.distance > 1)
    }

    // MARK: Dragging

    @Test func draggingRightTurnsTheCameraLeftAroundTheModel() {
        let turned = OrbitCamera.alongY.dragged(by: SIMD2(100, 0))
        #expect(turned.yaw == -100 * OrbitCamera.radiansPerPoint)
        #expect(turned.pitch == 0 && turned.zoom == 1)
    }

    @Test func draggingDownRaisesTheCamera() {
        #expect(OrbitCamera.alongY.dragged(by: SIMD2(0, 50)).pitch == 50 * OrbitCamera.radiansPerPoint)
    }

    @Test(arguments: [10_000.0, -10_000.0])
    func pitchStopsStraightAboveOrBelow(_ points: Double) {
        let pitch = OrbitCamera.alongY.dragged(by: SIMD2(0, points)).pitch
        #expect(pitch == (points > 0 ? .pi / 2 : -.pi / 2))
    }

    @Test func noDragIsNoChange() {
        #expect(OrbitCamera.home.dragged(by: .zero) == .home)
    }

    // MARK: Zooming

    @Test func zoomingInMovesCloser() {
        let closer = OrbitCamera.home.zoomed(by: OrbitCamera.zoomStep)
        #expect(closer.zoom == OrbitCamera.zoomStep)
        #expect(closer.distance < OrbitCamera.home.distance)
    }

    @Test(arguments: [1e9, 1e-9, 0])
    func zoomStaysInItsRange(_ factor: Double) {
        let zoom = OrbitCamera.home.zoomed(by: factor).zoom
        #expect(OrbitCamera.zoomRange.contains(zoom))
    }
}

/// A pinch zooms from the zoom it began at, within the zoom range, leaving
/// the camera's angles to any drag.
@Suite("Orbit camera — pinch")
struct OrbitCameraPinchTests {

    @Test func aPinchMagnifiesTheZoomItBeganAt() {
        #expect(OrbitCamera.home.zoom(from: 2, magnifiedBy: 1.5).zoom == 3)
        #expect(OrbitCamera.home.zoom(from: 2, magnifiedBy: 0.5).zoom == 1)
    }

    @Test func aMagnificationOfOneLeavesTheStartingZoom() {
        #expect(OrbitCamera.home.zoom(from: 4, magnifiedBy: 1).zoom == 4)
    }

    /// The angles are the camera's own, not the pinch start's.
    @Test func aPinchKeepsTheCurrentAngles() {
        let turned = OrbitCamera(yaw: 1, pitch: -0.5, zoom: 1)
        let pinched = turned.zoom(from: 1, magnifiedBy: 2)
        #expect(pinched.yaw == 1 && pinched.pitch == -0.5 && pinched.zoom == 2)
    }

    @Test(arguments: [1e9, 1e-9])
    func aPinchStaysInTheZoomRange(_ magnification: Double) {
        #expect(OrbitCamera.zoomRange.contains(OrbitCamera.home.zoom(from: 1, magnifiedBy: magnification).zoom))
    }

    @Test(arguments: [0, -1, Double.nan, .infinity])
    func aMagnificationThatIsntAPositiveNumberChangesNothing(_ magnification: Double) {
        let camera = OrbitCamera(yaw: 0.3, pitch: 0.2, zoom: 1.7)
        #expect(camera.zoom(from: 5, magnifiedBy: magnification) == camera)
    }
}
