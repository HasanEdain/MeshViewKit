import simd

nonisolated extension AxesLayout {

    /// The ruler's labels, one at each labelled tick within the reach and
    /// one "0" at the origin, in priority order: the origin, then outward
    /// by distance from it, so when labels crowd, those nearest the origin
    /// stay. None unless `style` shows the axes, and none on the camera's
    /// side of `nearClip`, where the ticks they name are cut away.
    func labelAnchors(_ style: AxesStyleV1) -> [RulerLabelAnchor] {
        guard style.showsAxes else { return [] }
        var ranked: [(rank: Int, anchor: RulerLabelAnchor)] = []
        if let band = AxesFade.band(distance: length(origin - focus), reach: reach) {
            ranked.append((0, RulerLabelAnchor(point: origin, axis: Self.axisDirections[0], text: ruler.label(forMajorTick: 0),
                                               index: 0, opacity: AxesFade.opacity(band: band))))
        }
        for axis in Self.axisDirections {
            guard let chord = chord(through: origin, along: axis),
                  let indices = Self.indices(from: chord.lowerBound * placement.radius, to: chord.upperBound * placement.radius,
                                             spacing: ruler.major) else { continue }
            for index in indices where index != 0 {
                let point = origin + axis * (Double(index) * ruler.major * placement.scale)
                guard let band = AxesFade.band(distance: length(point - focus), reach: reach) else { continue }
                // `indices` keeps every index under 2⁵³, so `abs` can't overflow.
                ranked.append((abs(index),
                               RulerLabelAnchor(point: point, axis: axis, text: ruler.label(forMajorTick: index),
                                                index: index, opacity: AxesFade.opacity(band: band))))
            }
        }
        // Ranks tie across axes; the offset keeps the axes' order among equals.
        return ranked.enumerated().sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element.anchor)
            .filter { nearClip.keeps($0.point) }
    }
}
