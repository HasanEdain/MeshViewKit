/// Everything the axes are built from, and nothing more: when this doesn't
/// change, neither do they. It holds the camera's zoom, not the camera, so
/// orbiting never rebuilds them; and where a pan has moved the camera's
/// target, only to the nearest whole camera distance, so a pan rebuilds them
/// only when it has gone far enough for the fade to need moving.
nonisolated struct AxesInputs: Equatable {

    /// `nil` for an empty mesh, which shows no axes: with no model there is
    /// no scale for the ruler to read.
    let placement: ModelPlacement?
    let zoom: Double
    let viewHeight: Double
    let style: AxesStyleV1
    /// The camera's target, to the nearest whole camera distance.
    let focus: SIMD3<Double>

    init(mesh: MeshV1, zoom: Double, viewHeight: Double, style: AxesStyleV1, target: SIMD3<Double> = .zero) {
        placement = mesh.triangleCount > 0 ? ModelPlacement(mesh) : nil
        self.zoom = zoom
        self.viewHeight = viewHeight
        self.style = style
        let step = Self.camera(zoom: zoom).distance
        let snapped = (target / step).rounded(.toNearestOrAwayFromZero) * step
        focus = step > 0 && [snapped.x, snapped.y, snapped.z].allSatisfy(\.isFinite) ? snapped : .zero
    }

    private static func camera(zoom: Double) -> OrbitCamera {
        var camera = OrbitCamera.home
        camera.zoom = zoom
        return camera
    }

    /// The bars and labels to draw; none before the view has a height.
    var content: AxesContent {
        guard let placement, viewHeight > 0 else { return .none }
        var camera = Self.camera(zoom: zoom)
        camera.target = focus
        guard let layout = AxesLayout(placement: placement, camera: camera, viewHeight: viewHeight) else { return .none }
        return AxesContent(segments: layout.segments(style), labels: layout.labelAnchors(style))
    }
}
