import CoreGraphics
import Testing
@testable import MeshViewKit

@Suite("Label layout")
struct LabelLayoutTests {

    private static let width: CGFloat = 10
    private static let height: CGFloat = 6

    /// A label's frame starting at `x` on one line.
    private func label(at x: CGFloat) -> CGRect {
        CGRect(x: x, y: 0, width: Self.width, height: Self.height)
    }

    @Test func noLabelsKeepNone() {
        #expect(LabelLayout.kept([]).isEmpty)
    }

    @Test func aLoneLabelIsKept() {
        #expect(LabelLayout.kept([label(at: 0)]) == [0])
    }

    @Test func labelsWellApartAreAllKept() {
        #expect(LabelLayout.kept([label(at: 0), label(at: 50), label(at: 100)]) == [0, 1, 2])
    }

    @Test func ofTwoOverlappingTheFirstWins() {
        #expect(LabelLayout.kept([label(at: 0), label(at: 5)]) == [0])
        #expect(LabelLayout.kept([label(at: 5), label(at: 0)]) == [0])
    }

    @Test func exactlyTheGapApartIsEnough() {
        #expect(LabelLayout.kept([label(at: 0), label(at: Self.width + LabelLayout.gap)]) == [0, 1])
    }

    @Test func closerThanTheGapIsTooClose() {
        #expect(LabelLayout.kept([label(at: 0), label(at: Self.width + LabelLayout.gap - 0.5)]) == [0])
    }

    @Test func labelsStackedOnTopOfEachOtherClash() {
        let below = CGRect(x: 0, y: Self.height + 1, width: Self.width, height: Self.height)
        #expect(LabelLayout.kept([label(at: 0), below]) == [0])
    }

    /// A skipped label doesn't block the next: only kept labels count.
    @Test func aSkippedLabelFreesItsSpace() {
        let step = Self.width * 0.75
        #expect(LabelLayout.kept([label(at: 0), label(at: step), label(at: step * 2)]) == [0, 2])
    }

    @Test func aLabelWithNoSizeStillNeedsTheGap() {
        let point = CGRect(x: Self.width + 1, y: 0, width: 0, height: 0)
        #expect(LabelLayout.kept([label(at: 0), point]) == [0])
    }
}
