import CoreGraphics
import simd

/// Meshes built in code for the previews, so each state has a model to show.
/// Not limited to Debug: `#Preview` blocks compile in Release too, so a
/// Debug-only type here broke every Release build of the kit and its hosts.
nonisolated enum PreviewMeshes {

    /// A 20 × 10 × 6 box with a wedge beside it, so each axis looks different.
    static let boxAndWedge = MeshV1(triangles: box(min: SIMD3(0, 0, 0), max: SIMD3(20, 10, 6))
        + wedge(at: SIMD3(24, 0, 0), size: SIMD3(8, 10, 12)))

    /// A thin plate, 40 × 30 × 1: a model much wider than it is tall.
    static let plate = MeshV1(triangles: box(min: SIMD3(0, 0, 0), max: SIMD3(40, 30, 1)))

    /// A 20 × 10 × 6 box 300 units out on X and 200 on Y, on the X/Y plane:
    /// at Fit its axes are far out of view, though the grid it sits on isn't.
    static let farFromOrigin = MeshV1(triangles: box(min: SIMD3(300, 200, 0), max: SIMD3(320, 210, 6)))

    /// The view the label previews fill.
    static let labelViewSize = CGSize(width: 480, height: 360)

    /// The ruler's labels for `boxAndWedge`, placed for `camera` with
    /// nothing hidden, as the overlay would draw them.
    @MainActor
    static func placedLabels(camera: OrbitCamera) -> [PlacedLabel] {
        let anchors = AxesInputs(mesh: boxAndWedge, zoom: camera.zoom, viewHeight: labelViewSize.height, style: .standard).content.labels
        return LabelArrangement.arrange(anchors, camera: camera, viewSize: labelViewSize,
                                        measure: RulerLabels.size(of:), isHidden: { _ in false })
    }

    static func box(min p: SIMD3<Double>, max q: SIMD3<Double>) -> [TriangleV1] {
        let c = (0 ..< 8).map { i in SIMD3(i & 1 == 0 ? p.x : q.x, i & 2 == 0 ? p.y : q.y, i & 4 == 0 ? p.z : q.z) }
        // Each face as two triangles, counter-clockwise seen from outside.
        let faces = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
        return faces.flatMap { a, b, d, e in [TriangleV1(c[a], c[b], c[d]), TriangleV1(c[a], c[d], c[e])] }
    }

    /// A ramp rising along +X.
    static func wedge(at origin: SIMD3<Double>, size s: SIMD3<Double>) -> [TriangleV1] {
        let a = origin, b = origin + SIMD3(s.x, 0, 0), c = origin + SIMD3(s.x, s.y, 0), d = origin + SIMD3(0, s.y, 0)
        let e = origin + SIMD3(s.x, 0, s.z), f = origin + SIMD3(s.x, s.y, s.z)
        return [TriangleV1(a, d, c), TriangleV1(a, c, b), TriangleV1(b, c, f), TriangleV1(b, f, e),
                TriangleV1(a, b, e), TriangleV1(d, f, c), TriangleV1(a, e, f), TriangleV1(a, f, d)]
    }
}
