import CoreGraphics
import simd

/// Where the camera puts a point on screen, by the same perspective
/// RealityKit draws with: a vertical field of view of
/// `fieldOfViewDegrees`, the horizontal following the view's width.
nonisolated extension OrbitCamera {

    /// The nearest distance the camera draws, in view units; RealityKit's
    /// default, set on the camera explicitly so the two can't drift.
    static let nearClip = 0.01

    /// Screen points per view unit across the view's height, at one view
    /// unit in front of the camera.
    static func focalLength(viewHeight: Double) -> Double {
        viewHeight / 2 / tan(fieldOfViewDegrees * .pi / 180 / 2)
    }

    /// Screen points per view unit at the camera's target, the view's
    /// origin: the scale a ruler there is seen at.
    func pointsPerViewUnit(viewHeight: Double) -> Double {
        Self.focalLength(viewHeight: viewHeight) / distance
    }

    /// Where `point`, in view coordinates, appears in a view of `size`:
    /// origin top left, y down. `nil` when it is nearer than `nearClip` or
    /// behind the camera, where it isn't drawn.
    func project(_ point: SIMD3<Double>, viewSize: CGSize) -> CGPoint? {
        let offset = point - position
        let depth = dot(offset, -direction)
        guard depth >= Self.nearClip else { return nil }
        let focal = Self.focalLength(viewHeight: viewSize.height)
        return CGPoint(x: viewSize.width / 2 + dot(offset, right) / depth * focal,
                       y: viewSize.height / 2 - dot(offset, up) / depth * focal)
    }
}
