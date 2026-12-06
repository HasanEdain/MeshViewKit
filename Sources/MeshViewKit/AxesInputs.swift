/// Everything the axes are built from, and nothing more: when this doesn't
/// change, neither do they. It holds the camera rounded: its angles to the
/// nearest `angleStep`, so an orbit rebuilds them only once it has turned
/// far enough for the plane they stop at in front of the camera to need
/// moving; and its target to the nearest whole camera distance, so a pan
/// rebuilds them only once it has gone far enough for the fade to need moving.
nonisolated struct AxesInputs: Equatable {

    /// How finely the camera's angles are rounded. Rounding both moves the
    /// camera at most about a fifth of its distance, well inside the half
    /// that `NearClipPlane` stands in front of it.
    static let angleStep = Double.pi / 12

    /// `nil` for an empty mesh, which shows no axes: with no model there is
    /// no scale for the ruler to read.
    let placement: ModelPlacement?
    let viewHeight: Double
    let style: AxesStyleV1
    /// The camera at its own zoom, with its angles and target rounded.
    let camera: OrbitCamera

    init(mesh: MeshV1, camera: OrbitCamera, viewHeight: Double, style: AxesStyleV1) {
        placement = mesh.triangleCount > 0 ? ModelPlacement(mesh) : nil
        self.viewHeight = viewHeight
        self.style = style
        var rounded = camera
        // Yaw only turns, so whole turns are dropped before rounding.
        rounded.yaw = Self.rounded(camera.yaw.remainder(dividingBy: 2 * .pi), step: Self.angleStep)
        rounded.pitch = Self.rounded(camera.pitch, step: Self.angleStep)
        let step = camera.distance
        let snapped = (camera.target / step).rounded(.toNearestOrAwayFromZero) * step
        rounded.target = step > 0 && [snapped.x, snapped.y, snapped.z].allSatisfy(\.isFinite) ? snapped : .zero
        self.camera = rounded
    }

    /// `value` to the nearest multiple of `step`; 0 when it isn't a number.
    private static func rounded(_ value: Double, step: Double) -> Double {
        let multiple = (value / step).rounded(.toNearestOrAwayFromZero) * step
        return multiple.isFinite ? multiple : 0
    }

    /// The camera's target, to the nearest whole camera distance.
    var focus: SIMD3<Double> {
        camera.target
    }

    /// The bars and labels to draw; none before the view has a height.
    var content: AxesContent {
        guard let placement, viewHeight > 0 else { return .none }
        guard let layout = AxesLayout(placement: placement, camera: camera, viewHeight: viewHeight) else { return .none }
        return AxesContent(segments: layout.segments(style), labels: layout.labelAnchors(style))
    }
}
