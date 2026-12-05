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

    @Test(arguments: [CGVector(dx: 1, dy: 0), CGVector(dx: -3, dy: 0)])
    func anAxisAcrossTheScreenHasItsLabelBelow(_ along: CGVector) {
        let frame = frame(along)
        #expect(near(CGPoint(x: frame.midX, y: frame.midY), below))
        #expect(frame.size == Self.size)
    }

    @Test(arguments: [CGVector(dx: 0, dy: 1), CGVector(dx: 0, dy: -5)])
    func anUprightAxisHasItsLabelToTheRight(_ along: CGVector) {
        let frame = frame(along)
        #expect(near(CGPoint(x: frame.midX, y: frame.midY),
                     CGPoint(x: Self.anchor.x + LabelPlacement.offset + Self.size.width / 2, y: Self.anchor.y)))
    }

    @Test(arguments: [nil, CGVector(dx: 0, dy: 0), CGVector(dx: CGFloat.nan, dy: 0), CGVector(dx: CGFloat.infinity, dy: 1)])
    func anAxisWithNoDirectionOnScreenHasItsLabelBelow(_ along: CGVector?) {
        let frame = frame(along)
        #expect(near(CGPoint(x: frame.midX, y: frame.midY), below))
    }

    @Test(arguments: [CGVector(dx: 1, dy: 1), CGVector(dx: -1, dy: -1), CGVector(dx: 1, dy: -1)])
    func aSlantedAxisHasItsLabelOnTheLowerSide(_ along: CGVector) {
        #expect(frame(along).midY > Self.anchor.y)
    }

    @Test(arguments: [CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 1)])
    func flippedPutsTheLabelOppositeAcrossTheTick(_ along: CGVector) {
        let usual = frame(along)
        let flipped = LabelPlacement.frame(anchor: Self.anchor, along: along, size: Self.size, flipped: true)
        #expect(near(CGPoint(x: (usual.midX + flipped.midX) / 2, y: (usual.midY + flipped.midY) / 2), Self.anchor))
    }

    /// The label clears its tick by the offset, whichever way the axis runs.
    @Test(arguments: [CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 1), CGVector(dx: 2, dy: -1)])
    func theLabelNeverCoversItsTick(_ along: CGVector) {
        let padded = frame(along).insetBy(dx: -LabelPlacement.offset / 2, dy: -LabelPlacement.offset / 2)
        #expect(!padded.contains(Self.anchor))
    }
}
