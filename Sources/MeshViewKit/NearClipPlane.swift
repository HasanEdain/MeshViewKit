import simd

/// The plane in front of the camera where the axes, their ticks and the
/// grid stop. Without it an axis pointing at the viewer runs right past the
/// lens, and a bar sized for the target's depth fills the view there.
nonisolated struct NearClipPlane: Equatable {

    /// How far in front of the camera the plane stands, in camera distances:
    /// halfway to the target, so a bar there is drawn at most twice as wide
    /// as at the target, with room for `AxesInputs` rounding the camera's
    /// angles.
    static let depthPerCameraDistance = 0.5

    /// A point on the plane.
    let point: SIMD3<Double>
    /// The plane's unit normal, pointing away from the camera: the side kept.
    let normal: SIMD3<Double>

    init(camera: OrbitCamera) {
        normal = -camera.direction
        point = camera.position + normal * (camera.distance * Self.depthPerCameraDistance)
    }

    /// How far `p` is beyond the plane; negative on the camera's side.
    private func height(of p: SIMD3<Double>) -> Double {
        dot(p - point, normal)
    }

    /// Whether `p` is on the plane or beyond it.
    func keeps(_ p: SIMD3<Double>) -> Bool {
        height(of: p) >= 0
    }

    /// The part of `segment` on the plane or beyond it; `nil` when all of it
    /// is on the camera's side.
    func clipped(_ segment: AxesSegment) -> AxesSegment? {
        let atStart = height(of: segment.start), atEnd = height(of: segment.end)
        switch (atStart >= 0, atEnd >= 0) {
        case (true, true):
            return segment
        case (false, false):
            return nil
        case (true, false), (false, true):
            // The ends lie on opposite sides, so the heights differ.
            let cut = segment.start + (segment.end - segment.start) * (atStart / (atStart - atEnd))
            let start = atStart >= 0 ? segment.start : cut
            let end = atStart >= 0 ? cut : segment.end
            return AxesSegment(start: start, end: end, width: segment.width, part: segment.part, band: segment.band)
        }
    }
}
