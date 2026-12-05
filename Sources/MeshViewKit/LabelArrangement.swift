import CoreGraphics
import simd

/// Which ruler labels to draw this frame, and where. Each axis labels a
/// steady step of its labelled ticks (every 1st, 2nd, 5th, 10th, 20th…),
/// the smallest at which its labels and the origin's don't crowd, so the
/// numbers read evenly. The step is chosen from where every label would
/// sit, hidden or not, so the model coming and going doesn't change it.
/// Then a label is dropped when the model hides its tick or covers any of
/// its text: labels never move off their side of the axis, and never sit
/// over the model. Last, labels of different axes that would crowd one
/// nearer the origin are dropped (`LabelLayout`).
nonisolated enum LabelArrangement {

    /// Where a label's frame is tested against the model, as fractions of
    /// its width and height: its corners and its middle.
    static let probes: [CGPoint] = [CGPoint(x: 0, y: 0), CGPoint(x: 1, y: 0), CGPoint(x: 0, y: 1), CGPoint(x: 1, y: 1), CGPoint(x: 0.5, y: 0.5)]
    /// How far along its axis, in view units, a label looks to find which
    /// way the axis runs on screen.
    static let directionStep = 0.01

    /// A label with the frame it would fill, and its place in priority order.
    private typealias Candidate = (order: Int, label: RulerLabelAnchor, frame: CGRect)

    /// `labels`, in priority order, placed for `camera` in a view of
    /// `viewSize`. `measure` gives a text's size on screen; `isHidden` says
    /// whether the model stands between the camera and a view point.
    static func arrange(_ labels: [RulerLabelAnchor], camera: OrbitCamera, viewSize: CGSize,
                        measure: (String) -> CGSize, isHidden: (SIMD3<Double>) -> Bool) -> [PlacedLabel] {
        let candidates: [Candidate] = labels.enumerated().compactMap { order, label in
            guard let anchor = camera.project(label.point, viewSize: viewSize) else { return nil }
            let along = camera.project(label.point + label.axis * directionStep, viewSize: viewSize)
                .map { CGVector(dx: $0.x - anchor.x, dy: $0.y - anchor.y) }
            return (order, label, LabelPlacement.frame(anchor: anchor, along: along, size: measure(label.text)))
        }
        let origin = candidates.filter { $0.label.index == 0 }
        var chosen = origin
        for axis in AxesLayout.axisDirections {
            let onAxis = candidates.filter { $0.label.index != 0 && $0.label.axis == axis }
            guard let step = steadyStep(onAxis, beside: origin) else { continue }
            chosen += onAxis.filter { $0.label.index % step == 0 }
        }
        let visible = chosen.sorted { $0.order < $1.order }.filter { candidate in
            !isHidden(candidate.label.point) && !covers(candidate, camera: camera, viewSize: viewSize, isHidden: isHidden)
        }
        let placed = visible.map { PlacedLabel(text: $0.label.text, frame: $0.frame, opacity: $0.label.opacity) }
        return LabelLayout.kept(placed.map(\.frame)).map { placed[$0] }
    }

    /// The smallest step at which an axis's labels, with the origin's, all
    /// stand clear of each other; `nil` when none does.
    private static func steadyStep(_ onAxis: [Candidate], beside origin: [Candidate]) -> Int? {
        let farthest = onAxis.map { abs($0.label.index) }.max() ?? 1
        return steps(upTo: farthest).first { step in
            let frames = (origin + onAxis.filter { $0.label.index % step == 0 }).map(\.frame)
            return LabelLayout.kept(frames).count == frames.count
        }
    }

    /// 1, 2, 5, 10, 20, 50… up to the first step past `largest`, which
    /// labels at most one tick an axis.
    static func steps(upTo largest: Int) -> [Int] {
        var steps = [1]
        var decade = 1
        while steps.last.map({ $0 <= largest }) ?? false, decade <= Int.max / 100 {
            steps += [2, 5, 10].map { $0 * decade }
            decade *= 10
        }
        return steps
    }

    /// Whether the model covers any of the label's text, tested at its tick's depth.
    private static func covers(_ candidate: Candidate, camera: OrbitCamera, viewSize: CGSize, isHidden: (SIMD3<Double>) -> Bool) -> Bool {
        let depth = camera.depth(of: candidate.label.point)
        let frame = candidate.frame
        return probes.contains { probe in
            let screen = CGPoint(x: frame.minX + probe.x * frame.width, y: frame.minY + probe.y * frame.height)
            return isHidden(camera.unproject(screen, depth: depth, viewSize: viewSize))
        }
    }
}
