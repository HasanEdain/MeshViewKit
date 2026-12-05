import simd

/// The ray that says whether the model hides a point: from the camera to
/// just short of the point, so a tick lying on the model's own surface (an
/// axis along an edge) isn't hidden by the face it sits on.
nonisolated extension OrbitCamera {

    /// How far short of the point the ray stops, in view units.
    static let occlusionClearance = 1e-3

    /// The ray, in view coordinates; `nil` when the point is no farther from
    /// the camera than the clearance, so nothing can come between them.
    func occlusionRay(to point: SIMD3<Double>) -> (from: SIMD3<Double>, to: SIMD3<Double>)? {
        let span = point - position
        let distance = length(span)
        guard distance.isFinite, distance > Self.occlusionClearance else { return nil }
        return (position, point - span / distance * Self.occlusionClearance)
    }
}
