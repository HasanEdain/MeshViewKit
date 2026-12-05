import CoreGraphics
import Testing
@testable import MeshViewKit

@Suite("Label placement")
struct LabelPlacementTests {

    private static let anchor = CGPoint(x: 100, y: 100)
    private static let size = CGSize(width: 20, height: 10)
    private static let tolerance: CGFloat = 1e-9

    private func near(_ a: CGPoint, _ b: CGPoint) -> Bool {
        abs(a.x - b.x) < Self.tolerance && abs(a.y - b.y) < Self.tolerance
    }

    private func frame(_ along: CGVector?) -> CGRect {
        LabelPlacement.frame(anchor: Self.anchor, along: along, size: Self.size)
    }

    private var below: CGPoint {
        CGPoint(x: Self.anchor.x, y: Self.anchor.y + LabelPlacement.offset + Self.size.height / 2)
    }

    private var right: CGPoint {
        CGPoint(x: Self.anchor.x + LabelPlacement.offset + Self.size.width / 2, y: Self.anchor.y)
    }

    private func middle(_ frame: CGRect) -> CGPoint {
        CGPoint(x: frame.midX, y: frame.midY)
    }

    @Test func anAxisPointingRightHasItsLabelBelow() {
        let frame = frame(CGVector(dx: 1, dy: 0))
        #expect(near(middle(frame), below))
        #expect(frame.size == Self.size)
    }

    @Test func anAxisPointingUpHasItsLabelToTheRight() {
        #expect(near(middle(frame(CGVector(dx: 0, dy: -5))), right))
    }

    /// A quarter turn clockwise from the axis: pointing left, the label is
    /// above; pointing down, to the left.
    @Test func theSideTurnsWithTheAxis() {
        #expect(frame(CGVector(dx: -3, dy: 0)).maxY < Self.anchor.y)
        #expect(frame(CGVector(dx: 0, dy: 1)).maxX < Self.anchor.x)
    }

    /// The bug this rule replaced: an upright axis leaning a hair either way
    /// sent its labels to opposite sides.
    @Test(arguments: [CGFloat(1e-3), -1e-3, 1e-9, -1e-9])
    func anAxisLeaningAHairFromUprightKeepsItsLabelsOnTheRight(_ lean: CGFloat) {
        let frame = frame(CGVector(dx: lean, dy: -1))
        #expect(frame.minX > Self.anchor.x)
        #expect(abs(frame.midY - Self.anchor.y) < 0.1)
    }

    /// Turning the axis a little moves the label a little, all the way round.
    @Test func theLabelMovesSmoothlyAsTheAxisTurns() {
        let steps = 720
        var last = middle(frame(CGVector(dx: 1, dy: 0)))
        for step in 1 ... steps {
            let angle = Double(step) / Double(steps) * 2 * .pi
            let now = middle(frame(CGVector(dx: cos(angle), dy: sin(angle))))
            #expect(hypot(now.x - last.x, now.y - last.y) < 1)
            last = now
        }
    }

    @Test(arguments: [nil, CGVector(dx: 0, dy: 0), CGVector(dx: CGFloat.nan, dy: 0), CGVector(dx: CGFloat.infinity, dy: 1)])
    func anAxisWithNoDirectionOnScreenHasItsLabelBelow(_ along: CGVector?) {
        #expect(near(middle(frame(along)), below))
    }

    /// The label clears its tick by the offset, whichever way the axis runs.
    @Test(arguments: [CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 1), CGVector(dx: 2, dy: -1)])
    func theLabelNeverCoversItsTick(_ along: CGVector) {
        let padded = frame(along).insetBy(dx: -LabelPlacement.offset / 2, dy: -LabelPlacement.offset / 2)
        #expect(!padded.contains(Self.anchor))
    }
}
