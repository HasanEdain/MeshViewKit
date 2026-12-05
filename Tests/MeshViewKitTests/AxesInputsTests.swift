import Testing
@testable import MeshViewKit

@Suite("Axes inputs")
struct AxesInputsTests {

    private static let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))

    @Test func aModelInAViewShowsAxes() {
        #expect(!AxesInputs(mesh: Self.box, zoom: 1, viewHeight: 360, style: .standard).content.segments.isEmpty)
    }

    @Test func anEmptyMeshShowsNoAxes() {
        #expect(AxesInputs(mesh: MeshV1(), zoom: 1, viewHeight: 360, style: .standard).content.segments.isEmpty)
    }

    @Test(arguments: [0.0, -10])
    func aViewWithNoHeightShowsNoAxes(_ height: Double) {
        #expect(AxesInputs(mesh: Self.box, zoom: 1, viewHeight: height, style: .standard).content.segments.isEmpty)
    }

    /// Orbiting changes only the camera's angles, which the inputs don't
    /// hold, so the axes aren't rebuilt; zooming does change them.
    @Test func onlyTheZoomOfTheCameraMatters() {
        let inputs = AxesInputs(mesh: Self.box, zoom: 1, viewHeight: 360, style: .standard)
        #expect(inputs == AxesInputs(mesh: Self.box, zoom: 1, viewHeight: 360, style: .standard))
        #expect(inputs != AxesInputs(mesh: Self.box, zoom: 2, viewHeight: 360, style: .standard))
    }
}
