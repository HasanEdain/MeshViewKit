import simd

/// One straight piece of the axes or the grid, in view coordinates: a
/// square bar `width` across from `start` to `end`, drawn in its part's
/// color at its fade band's opacity.
nonisolated struct AxesSegment: Equatable {

    /// Which of the host's choices a segment belongs to: the axes and
    /// their ticks, or the grid.
    enum Part: Int, CaseIterable {
        case axes
        case grid

        /// The part's opacity before fading: the grid is quieter than the
        /// axes, so it reads as a backdrop.
        var baseOpacity: Double {
            switch self {
            case .axes: 1
            case .grid: 0.35
            }
        }
    }

    let start: SIMD3<Double>
    let end: SIMD3<Double>
    let width: Double
    let part: Part
    /// The fade band, 0 (opaque) to `AxesFade.bandCount - 1` (faintest).
    let band: Int
}
