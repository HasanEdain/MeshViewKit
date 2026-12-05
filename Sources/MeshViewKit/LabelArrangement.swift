import CoreGraphics
import simd

/// Which ruler labels to draw this frame, and where. A label is dropped
/// when the model hides its tick. Otherwise it goes on its preferred side
/// of the axis, or the other side when the model covers the first, or is
/// dropped when it covers both: text never sits over the model. Last,
/// labels that would crowd one nearer the origin are dropped
/// (`LabelLayout`).
nonisolated enum LabelArrangement {

    /// Where a label's frame is tested against the model, as fractions of
    /// its width and height: its corners and its middle.
    static let probes: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 0.5, y: 0.5)]
    /// How far along its axis, in view units, a label looks to find which
    /// way the axis runs on screen.
    static let directionStep = 0.01

    /// `labels`, in priority order, placed for `camera` in a view of
    /// `viewSize`. `measure` gives a text's size on screen; `isHidden` says
    /// whether the model stands between the camera and a view point.
    static func arrange(_ labels: [RulerLabelAnchor], camera: OrbitCamera, viewSize: CGSize,
                        measure: (String) -> CGSize, isHidden: (SIMD3<Double>) -> Bool) -> [PlacedLabel] {
        let placed = labels.compactMap { label -> PlacedLabel? in
            guard let anchor = camera.project(label.point, viewSize: viewSize), !isHidden(label.point) else { return nil }
            let along = camera.project(label.point + label.axis * directionStep, viewSize: viewSize)
                .map { CGVector(dx: $0.x - anchor.x, dy: $0.y - anchor.y) }
            let size = measure(label.text)
            let depth = camera.depth(of: label.point)
            for flipped in [false, true] {
                let frame = LabelPlacement.frame(anchor: anchor, along: along, size: size, flipped: flipped)
                let covered = probes.contains { probe in
                    let screen = CGPoint(x: frame.minX + probe.x * frame.width, y: frame.minY + probe.y * frame.height)
                    return isHidden(camera.unproject(screen, depth: depth, viewSize: viewSize))
                }
                if !covered { return PlacedLabel(text: label.text, frame: frame, opacity: label.opacity) }
            }
            return nil
        }
        return LabelLayout.kept(placed.map(\.frame)).map { placed[$0] }
    }
}
