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

    /// The segments to draw; none before the view has a height.
    var segments: [AxesSegment] {
        guard let placement, viewHeight > 0 else { return [] }
        var camera = OrbitCamera.home
        camera.zoom = zoom
        return AxesLayout(placement: placement, camera: camera, viewHeight: viewHeight)?.segments(style) ?? []
    }
}
