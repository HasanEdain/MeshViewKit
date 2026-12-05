import CoreGraphics

/// Where a ruler label goes on screen: beside its tick, off the axis, so
/// the axis never runs through the text. It sits a quarter turn clockwise
/// from the way its axis points: below an axis pointing right, right of
/// one pointing up. That side turns smoothly as the view orbits, so labels
/// never jump across their axis; a rule like "below, or right when upright"
/// can't, since an axis leaning a hair either way of upright would flip it.
nonisolated enum LabelPlacement {

    /// The clear space between the tick and the label's nearest edge, in points.
    static let offset: CGFloat = 6

    /// The frame of a label of `size` for a tick at `anchor`, whose axis runs
    /// on screen along `along`; `nil` or no length (an axis pointing at the
    /// viewer) puts it below.
    static func frame(anchor: CGPoint, along: CGVector?, size: CGSize) -> CGRect {
        let side = sideways(along)
        // Far enough out that the label's nearest edge clears the offset.
        let distance = offset + (abs(side.dx) * size.width + abs(side.dy) * size.height) / 2
        let center = CGPoint(x: anchor.x + side.dx * distance, y: anchor.y + side.dy * distance)
        return CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
    }

    /// The unit direction a quarter turn clockwise on screen (y down) from
    /// the way the axis points.
    private static func sideways(_ along: CGVector?) -> CGVector {
        guard let along else { return CGVector(dx: 0, dy: 1) }
        let length = (along.dx * along.dx + along.dy * along.dy).squareRoot()
        guard length > 0, length.isFinite else { return CGVector(dx: 0, dy: 1) }
        return CGVector(dx: -along.dy / length, dy: along.dx / length)
    }
}
