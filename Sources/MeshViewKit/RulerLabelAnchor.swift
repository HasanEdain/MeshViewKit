import simd

/// One label of the ruler, where it belongs in the view: the labelled
/// tick's point in view coordinates, the axis it reads along, its text and
/// its fade. Where it lands on screen depends on the camera's angle, so the
/// overlay projects it every frame; this holds only what doesn't.
nonisolated struct RulerLabelAnchor: Equatable {

    let point: SIMD3<Double>
    /// The unit direction of the label's axis, so the label can sit beside it.
    let axis: SIMD3<Double>
    let text: String
    /// Which labelled tick it is, counted from the origin (0), so an axis
    /// can label every second or fifth one evenly.
    let index: Int
    /// Its fade band's opacity, so a label fades with its tick.
    let opacity: Double
}
