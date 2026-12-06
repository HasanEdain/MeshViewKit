import simd
import Testing
@testable import MeshViewKit

/// Looking straight down an axis, the axis runs at the camera: it stops
/// at the near clip plane instead of passing the lens, where its bar and
/// ticks, sized for the target's depth, would fill the view.
@Suite("Axes — near the camera")
struct AxesNearCameraTests {

    private static let tolerance = 1e-9
    private static let box = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(-10, -5, -3), max: SIMD3(10, 5, 3)))
    private static let views: [(camera: OrbitCamera, axis: SIMD3<Double>)] = [
        (.alongX, SIMD3(1, 0, 0)), (.alongY, SIMD3(0, -1, 0)), (.alongZ, SIMD3(0, 0, 1)),
    ]

    private func layout(_ camera: OrbitCamera) throws -> AxesLayout {
        try #require(AxesLayout(placement: ModelPlacement(Self.box), camera: camera, viewHeight: 360))
    }

    private static func nearest(_ camera: OrbitCamera) -> Double {
        camera.distance * NearClipPlane.depthPerCameraDistance - tolerance
    }

    @Test(arguments: 0 ..< 3)
    func nothingIsDrawnNearerThanThePlane(_ view: Int) throws {
        let camera = Self.views[view].camera
        for segment in try layout(camera).segments(.standard) {
            #expect(camera.depth(of: segment.start) >= Self.nearest(camera))
            #expect(camera.depth(of: segment.end) >= Self.nearest(camera))
        }
    }

    @Test(arguments: 0 ..< 3)
    func noLabelIsNearerThanThePlane(_ view: Int) throws {
        let camera = Self.views[view].camera
        let labels = try layout(camera).labelAnchors(.standard)
        #expect(!labels.isEmpty)
        for label in labels {
            #expect(camera.depth(of: label.point) >= Self.nearest(camera))
        }
    }

    /// The axis pointing at the camera still runs from the plane away
    /// through the target, so it shows as a point at the origin.
    @Test(arguments: 0 ..< 3)
    func theAxisAtTheCameraStillReachesPastTheTarget(_ view: Int) throws {
        let (camera, axis) = Self.views[view]
        let layout = try layout(camera)
        let wide = layout.segments(.standard).filter {
            $0.part == .axes && abs($0.width * layout.pointsPerViewUnit - AxesLayout.axisWidth) < Self.tolerance
                && length(cross(normalize($0.end - $0.start), axis)) < Self.tolerance
        }
        let depths = wide.flatMap { [camera.depth(of: $0.start), camera.depth(of: $0.end)] }
        let nearestDrawn = try #require(depths.min())
        #expect(abs(nearestDrawn - camera.distance * NearClipPlane.depthPerCameraDistance) < 1e-6)
        #expect(try #require(depths.max()) > camera.distance)
    }
}
