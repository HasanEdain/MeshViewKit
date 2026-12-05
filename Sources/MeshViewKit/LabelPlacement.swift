import CoreGraphics

/// Where a ruler label goes on screen: beside its tick, off the axis, so
/// the axis never runs through the text. It sits below an axis that runs
/// across the screen and to the right of one that runs up it, or, flipped,
/// on the other side.
nonisolated enum LabelPlacement {

    /// The clear space between the tick and the label's nearest edge, in points.
    static let offset: CGFloat = 6
    /// Below this, an axis counts as running straight up the screen.
    private static let level: CGFloat = 1e-6

    /// The frame of a label of `size` for a tick at `anchor`, whose axis runs
    /// on screen along `along`; `nil` or no length (an axis pointing at the
    /// viewer) puts it below. `flipped` puts it on the other side.
    static func frame(anchor: CGPoint, along: CGVector?, size: CGSize, flipped: Bool = false) -> CGRect {
        let preferred = sideways(along)
        let side = flipped ? CGVector(dx: -preferred.dx, dy: -preferred.dy) : preferred
        // Far enough out that the label's nearest edge clears the offset.
        let distance = offset + (abs(side.dx) * size.width + abs(side.dy) * size.height) / 2
        let center = CGPoint(x: anchor.x + side.dx * distance, y: anchor.y + side.dy * distance)
        return CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height)
    }

    /// The unit direction across the axis, turned down the screen, or right
    /// when the axis is upright.
    private static func sideways(_ along: CGVector?) -> CGVector {
        guard let along else { return CGVector(dx: 0, dy: 1) }
        let length = (along.dx * along.dx + along.dy * along.dy).squareRoot()
        guard length > 0, length.isFinite else { return CGVector(dx: 0, dy: 1) }
        var side = CGVector(dx: -along.dy / length, dy: along.dx / length)
        if side.dy < -level || (abs(side.dy) <= level && side.dx < 0) {
            side = CGVector(dx: -side.dx, dy: -side.dy)
        }
        return side
    }
}
