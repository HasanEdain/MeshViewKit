/// Everything the axes are built from, and nothing more: when this doesn't
/// change, neither do they. It holds the camera's zoom, not the camera, so
/// orbiting never rebuilds them.
nonisolated struct AxesInputs: Equatable {

    /// `nil` for an empty mesh, which shows no axes: with no model there is
    /// no scale for the ruler to read.
    let placement: ModelPlacement?
    let zoom: Double
    let viewHeight: Double
    let style: AxesStyleV1

    init(mesh: MeshV1, zoom: Double, viewHeight: Double, style: AxesStyleV1) {
        placement = mesh.triangleCount > 0 ? ModelPlacement(mesh) : nil
        self.zoom = zoom
        self.viewHeight = viewHeight
        self.style = style
    }

    /// The bars and labels to draw; none before the view has a height.
    var content: AxesContent {
        guard let placement, viewHeight > 0 else { return .none }
        var camera = OrbitCamera.home
        camera.zoom = zoom
        guard let layout = AxesLayout(placement: placement, camera: camera, viewHeight: viewHeight) else { return .none }
        return AxesContent(segments: layout.segments(style), labels: layout.labelAnchors(style))
    }
}
