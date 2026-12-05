import simd

/// Where the camera stands around the model, as plain numbers: an angle
/// about the Z axis (`yaw`), a height angle (`pitch`, from straight below to
/// straight above) and a `zoom` (1 fits the model). The model is Z-up, as
/// OpenSCAD's is, and scaled into a unit sphere at the origin
/// (`MeshScene`), so these alone place the camera for any mesh.
///
/// `yaw` 0, `pitch` 0 looks from the front (−Y) toward +Y; `yaw` π/2 from
/// +X; `pitch` π/2 from above, with +X right and +Y up on screen.
nonisolated struct OrbitCamera: Equatable {

    var yaw: Double
    var pitch: Double
    var zoom: Double
    /// The point the camera looks at and turns about, in view coordinates:
    /// the model's centre (the origin) until a pan moves it.
    var target = SIMD3<Double>.zero

    /// The vertical field of view.
    static let fieldOfViewDegrees: Double = 45
    /// Room around a fitted model, as a fraction of its sphere.
    static let fitMargin = 1.1
    static let zoomRange = 0.1 ... 50.0
    /// How much one zoom button press changes the zoom.
    static let zoomStep = 1.25
    /// How far a one-point drag turns the view.
    static let radiansPerPoint = 0.01

    static let home = OrbitCamera(yaw: .pi / 6, pitch: .pi / 6, zoom: 1)
    /// Looking along −X, from +X, at the YZ plane.
    static let alongX = OrbitCamera(yaw: .pi / 2, pitch: 0, zoom: 1)
    /// Looking along +Y, from the front, at the XZ plane.
    static let alongY = OrbitCamera(yaw: 0, pitch: 0, zoom: 1)
    /// Looking down from +Z at the XY plane.
    static let alongZ = OrbitCamera(yaw: 0, pitch: .pi / 2, zoom: 1)

    /// The unit vector from the model's center to the camera.
    var direction: SIMD3<Double> {
        SIMD3(cos(pitch) * sin(yaw), -cos(pitch) * cos(yaw), sin(pitch))
    }

    /// Screen right, as a world direction. Level at every pitch, so the view
    /// never rolls, even straight down.
    var right: SIMD3<Double> {
        SIMD3(cos(yaw), sin(yaw), 0)
    }

    /// Screen up, as a world direction.
    var up: SIMD3<Double> {
        cross(right, -direction)
    }

    /// The camera's distance from the center of the unit sphere.
    var distance: Double {
        Self.fitMargin / sin(Self.fieldOfViewDegrees * .pi / 180 / 2) / zoom
    }

    var position: SIMD3<Double> {
        target + direction * distance
    }

    /// The camera's orientation: RealityKit's camera looks down its own −Z
    /// with +Y up, so its axes are screen right, screen up and `direction`.
    var rotation: simd_quatd {
        simd_quatd(simd_double3x3(columns: (right, up, direction)))
    }

    /// The camera turned by a drag of `translation` points from where it was:
    /// right turns the model right, down tips its top toward the viewer.
    func dragged(by translation: SIMD2<Double>) -> OrbitCamera {
        var turned = self
        turned.pitch = min(.pi / 2, max(-.pi / 2, pitch + translation.y * Self.radiansPerPoint))
        turned.yaw = yaw - translation.x * Self.radiansPerPoint
        return turned
    }

    /// The camera at `startZoom` magnified by a pinch's `magnification`
    /// (1 at the pinch's start), kept within `zoomRange`; its angles are its
    /// own, so a drag during the pinch still turns it. A magnification that
    /// isn't a positive finite number changes nothing.
    func zoom(from startZoom: Double, magnifiedBy magnification: Double) -> OrbitCamera {
        guard magnification.isFinite, magnification > 0 else { return self }
        var pinched = self
        pinched.zoom = min(Self.zoomRange.upperBound, max(Self.zoomRange.lowerBound, startZoom * magnification))
        return pinched
    }

    /// The camera zoomed by `factor`, kept within `zoomRange`.
    func zoomed(by factor: Double) -> OrbitCamera {
        var zoomed = self
        zoomed.zoom = min(Self.zoomRange.upperBound, max(Self.zoomRange.lowerBound, zoom * factor))
        return zoomed
    }
}
