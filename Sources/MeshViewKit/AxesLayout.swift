import simd

/// Where the axes, their ticks and the grid go for one model, zoom and view
/// height, as segments in view coordinates. Positions go through
/// `ModelPlacement` in `Double`, so a model far from its origin keeps its
/// precision; they become `Float` only when the mesh is made (`AxesMesh`).
/// The camera's angle matters only where everything stops in front of the
/// camera (`NearClipPlane`); `AxesInputs` rounds it, so an orbit rebuilds
/// the layout only once it has turned a step.
nonisolated struct AxesLayout {

    /// Widths and lengths on screen, in points, at the camera's target.
    static let axisWidth = 1.5
    static let gridWidth = 1.0
    static let tickWidth = 1.0
    static let majorTickLength = 12.0
    static let minorTickLength = 6.0
    /// How many pieces a line crossing the whole reach is cut into, so its
    /// pieces can fade by band.
    static let piecesPerReach = 12.0
    /// The most ticks per axis, or grid lines per direction, ever built: a
    /// backstop, since the ruler's minimum spacing keeps real views far below.
    static let maximumLines = 2_000

    static let axisDirections: [SIMD3<Double>] = [SIMD3(1, 0, 0), SIMD3(0, 1, 0), SIMD3(0, 0, 1)]
    /// The way each axis's ticks lie: X's and Y's across their axis on the
    /// X/Y plane, as on a ruler laid on the floor; Z's along X.
    private static let tickDirections: [SIMD3<Double>] = [SIMD3(0, 1, 0), SIMD3(1, 0, 0), SIMD3(1, 0, 0)]

    let placement: ModelPlacement
    let ruler: RulerScale
    /// Screen points per view unit at the camera's target.
    let pointsPerViewUnit: Double
    /// How far from `focus` anything is drawn, in view units.
    let reach: Double
    /// Where the reach and the fade are measured from: the camera's target,
    /// which panning moves off the view's origin.
    let focus: SIMD3<Double>
    /// Where everything stops in front of the camera.
    let nearClip: NearClipPlane

    /// The layout for `camera`; `nil` when the zoom gives no ruler.
    init?(placement: ModelPlacement, camera: OrbitCamera, viewHeight: Double) {
        let pointsPerViewUnit = camera.pointsPerViewUnit(viewHeight: viewHeight)
        guard let ruler = RulerScale(pointsPerUnit: pointsPerViewUnit * placement.scale) else { return nil }
        self.placement = placement
        self.ruler = ruler
        self.pointsPerViewUnit = pointsPerViewUnit
        reach = camera.distance * AxesFade.reachPerCameraDistance
        focus = camera.target
        nearClip = NearClipPlane(camera: camera)
    }

    /// Everything `style` asks for. The grid leaves out its lines through
    /// the origin when the axes are drawn there. Each is cut at `nearClip`.
    func segments(_ style: AxesStyleV1) -> [AxesSegment] {
        let wanted = (style.showsAxes ? axes + ticks : []) + (style.showsGrid ? grid(skippingOrigin: style.showsAxes) : [])
        return wanted.compactMap(nearClip.clipped)
    }

    var origin: SIMD3<Double> {
        placement.viewPoint(.zero)
    }

    /// `points` on screen at the target, in view units.
    private func viewLength(_ points: Double) -> Double {
        points / pointsPerViewUnit
    }

    private var axes: [AxesSegment] {
        Self.axisDirections.flatMap { pieces(through: origin, along: $0, width: viewLength(Self.axisWidth), part: .axes) }
    }

    private var ticks: [AxesSegment] {
        zip(Self.axisDirections, Self.tickDirections).flatMap { ticks(along: $0, across: $1) }
    }

    private func ticks(along axis: SIMD3<Double>, across: SIMD3<Double>) -> [AxesSegment] {
        // The chord's ends are view units along the axis from the model's
        // origin; times the radius, they are the model's own units.
        guard let chord = chord(through: origin, along: axis),
              let indices = Self.indices(from: chord.lowerBound * placement.radius, to: chord.upperBound * placement.radius,
                                         spacing: ruler.minor) else { return [] }
        return indices.compactMap { index in
            guard index != 0 else { return nil }
            let center = origin + axis * (Double(index) * ruler.minor * placement.scale)
            guard let band = AxesFade.band(distance: length(center - focus), reach: reach) else { return nil }
            let half = viewLength(index % 10 == 0 ? Self.majorTickLength : Self.minorTickLength) / 2
            return AxesSegment(start: center - across * half, end: center + across * half,
                               width: viewLength(Self.tickWidth), part: .axes, band: band)
        }
    }

    /// Lines on the model's X/Y plane every labelled spacing: those across X
    /// run along Y, and the other way round.
    private func grid(skippingOrigin: Bool) -> [AxesSegment] {
        let families: [(across: SIMD3<Double>, along: SIMD3<Double>)] = [(SIMD3(1, 0, 0), SIMD3(0, 1, 0)), (SIMD3(0, 1, 0), SIMD3(1, 0, 0))]
        return families.flatMap { family -> [AxesSegment] in
            let target = dot(placement.center + focus * placement.radius, family.across)   // the focus's model coordinate across the lines
            let half = reach * placement.radius
            guard let indices = Self.indices(from: target - half, to: target + half, spacing: ruler.major) else { return [] }
            return indices.flatMap { index -> [AxesSegment] in
                guard !(skippingOrigin && index == 0) else { return [] }
                let point = placement.viewPoint(family.across * (Double(index) * ruler.major))
                return pieces(through: point, along: family.along, width: viewLength(Self.gridWidth), part: .grid)
            }
        }
    }

    /// The stretch of the line through `point` along the unit `direction`
    /// that lies within the reach of `focus`, as distances along it from
    /// `point`; `nil` when the line passes the reach by.
    func chord(through point: SIMD3<Double>, along direction: SIMD3<Double>) -> ClosedRange<Double>? {
        let nearest = dot(focus - point, direction)
        let clearance = length_squared(point + direction * nearest - focus)
        guard clearance < reach * reach else { return nil }
        let half = (reach * reach - clearance).squareRoot()
        return (nearest - half) ... (nearest + half)
    }

    /// The line's chord cut into pieces, each in the fade band of its middle.
    private func pieces(through point: SIMD3<Double>, along direction: SIMD3<Double>, width: Double, part: AxesSegment.Part) -> [AxesSegment] {
        guard let chord = chord(through: point, along: direction) else { return [] }
        let span = chord.upperBound - chord.lowerBound
        let count = max(1, Int((span / (reach / Self.piecesPerReach)).rounded(.up)))
        return (0 ..< count).compactMap { piece in
            let start = point + direction * (chord.lowerBound + span * Double(piece) / Double(count))
            let end = point + direction * (chord.lowerBound + span * Double(piece + 1) / Double(count))
            guard let band = AxesFade.band(distance: length((start + end) / 2 - focus), reach: reach) else { return nil }
            return AxesSegment(start: start, end: end, width: width, part: part, band: band)
        }
    }

    /// The multiples of `spacing` from `low` to `high`, as indices; `nil`
    /// when there are none, or (logged) more than `maximumLines` or too many
    /// to count exactly.
    static func indices(from low: Double, to high: Double, spacing: Double) -> ClosedRange<Int>? {
        let first = (low / spacing).rounded(.up), last = (high / spacing).rounded(.down)
        guard first.isFinite, last.isFinite, abs(first) < exactIntegerLimit, abs(last) < exactIntegerLimit else {
            MeshViewKitLog.view.error("axes skipped: the lines' indices can't be counted")
            return nil
        }
        guard first <= last else { return nil }
        guard last - first < Double(maximumLines) else {
            MeshViewKitLog.view.error("axes skipped: \(last - first + 1, privacy: .public) lines is over the limit")
            return nil
        }
        return Int(first) ... Int(last)
    }

    /// Beyond 2⁵³ a `Double` no longer holds every integer.
    private static let exactIntegerLimit = 9_007_199_254_740_992.0
}
