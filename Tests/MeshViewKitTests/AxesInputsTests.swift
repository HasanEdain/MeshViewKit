import simd
import Testing
@testable import MeshViewKit

@Suite("Axes inputs")
struct AxesInputsTests {

    private static let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))

    @Test func aModelInAViewShowsAxes() {
        #expect(!AxesInputs(mesh: Self.box, camera: .home, viewHeight: 360, style: .standard).content.segments.isEmpty)
    }

    @Test func anEmptyMeshShowsNoAxes() {
        #expect(AxesInputs(mesh: MeshV1(), camera: .home, viewHeight: 360, style: .standard).content.segments.isEmpty)
    }

    @Test(arguments: [0.0, -10])
    func aViewWithNoHeightShowsNoAxes(_ height: Double) {
        #expect(AxesInputs(mesh: Self.box, camera: .home, viewHeight: height, style: .standard).content.segments.isEmpty)
    }

    private func inputs(_ camera: OrbitCamera) -> AxesInputs {
        AxesInputs(mesh: Self.box, camera: camera, viewHeight: 360, style: .standard)
    }

    private func turned(yaw: Double = 0, pitch: Double = 0) -> OrbitCamera {
        var camera = OrbitCamera.home
        camera.yaw += yaw
        camera.pitch += pitch
        return camera
    }

    @Test func zoomingRebuildsTheAxes() {
        #expect(inputs(.home) != inputs(OrbitCamera.home.zoomed(by: 2)))
    }

    /// A turn of less than half a step rounds back to where it started.
    @Test(arguments: [(0.4, 0.0), (-0.4, 0.0), (0.0, 0.4), (0.0, -0.4), (0.4, 0.4)])
    func aSmallTurnDoesntRebuildTheAxes(_ yawSteps: Double, _ pitchSteps: Double) {
        let step = AxesInputs.angleStep
        #expect(inputs(.home) == inputs(turned(yaw: yawSteps * step, pitch: pitchSteps * step)))
    }

    @Test(arguments: [(1.0, 0.0), (0.0, 1.0), (-1.0, 0.0), (0.0, -1.0)])
    func aWholeStepRebuildsTheAxes(_ yawSteps: Double, _ pitchSteps: Double) {
        let step = AxesInputs.angleStep
        #expect(inputs(.home) != inputs(turned(yaw: yawSteps * step, pitch: pitchSteps * step)))
    }

    /// A drag can turn the yaw past a whole turn; it looks the same way.
    @Test(arguments: [2.0, -2.0, 6.0])
    func wholeTurnsOfYawDontRebuildTheAxes(_ turns: Double) {
        #expect(inputs(.home) == inputs(turned(yaw: turns * 2 * .pi)))
    }

    /// The rounded camera stays well behind the plane the axes stop at, so
    /// the true camera never reaches it: the worst case rounds both angles
    /// by half a step.
    @Test(arguments: [(0.5, 0.5), (-0.5, 0.5), (0.5, -0.5), (-0.49, -0.49)])
    func theRoundedCameraStaysCloseToTheTrueOne(_ yawSteps: Double, _ pitchSteps: Double) {
        let camera = turned(yaw: yawSteps * AxesInputs.angleStep, pitch: pitchSteps * AxesInputs.angleStep)
        let rounded = inputs(camera).camera
        #expect(length(rounded.position - camera.position) < camera.distance * NearClipPlane.depthPerCameraDistance / 2)
    }

    @Test(arguments: [Double.nan, .infinity])
    func aYawThatIsntANumberRoundsToZero(_ yaw: Double) {
        var camera = OrbitCamera.home
        camera.yaw = yaw
        #expect(inputs(camera).camera.yaw == 0)
    }
}
