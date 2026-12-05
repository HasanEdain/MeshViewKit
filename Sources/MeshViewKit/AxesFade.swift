/// How the axes and grid fade toward the edge of the view: opaque near the
/// camera's target, then stepping down through `bandCount` bands of
/// opacity to nothing at the reach. Bands, not a smooth fade, so each is
/// one plain transparent material and no shader is needed.
nonisolated enum AxesFade {

    /// How many opacity steps there are, the first opaque.
    static let bandCount = 6
    /// How far the axes reach from the camera's target, in camera distances;
    /// far enough to pass the view's edge at every angle the camera allows.
    static let reachPerCameraDistance = 3.0
    /// The share of the reach that stays opaque before the fade starts.
    static let opaqueFraction = 1.0 / 3

    /// The band for a point `distance` from the target, of a `reach`; `nil`
    /// at or beyond the reach, where nothing is drawn.
    static func band(distance: Double, reach: Double) -> Int? {
        guard reach > 0, distance >= 0, distance < reach else { return nil }
        let fraction = distance / reach
        guard fraction > opaqueFraction else { return 0 }
        let into = (fraction - opaqueFraction) / (1 - opaqueFraction)
        return min(bandCount - 1, 1 + Int(into * Double(bandCount - 1)))
    }

    /// The opacity of `band`, from 1 for band 0 down by equal steps.
    static func opacity(band: Int) -> Double {
        1 - Double(band) / Double(bandCount)
    }
}
