import CoreGraphics

/// Which of the ruler's labels to draw: each is kept unless it would come
/// within `gap` points of one already kept, so earlier labels win. The
/// caller orders them by priority (nearest the origin first, say).
nonisolated enum LabelLayout {

    /// The clear space kept around every label, in points.
    static let gap: CGFloat = 4

    /// The indices into `frames` of the labels to draw, in their order.
    static func kept(_ frames: [CGRect]) -> [Int] {
        var kept: [Int] = []
        var keptFrames: [CGRect] = []
        for (index, frame) in frames.enumerated() {
            let padded = frame.insetBy(dx: -gap / 2, dy: -gap / 2)
            guard !keptFrames.contains(where: { $0.intersects(padded) }) else { continue }
            kept.append(index)
            keptFrames.append(padded)
        }
        return kept
    }
}
