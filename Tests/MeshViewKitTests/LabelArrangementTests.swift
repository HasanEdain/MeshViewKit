import CoreGraphics
import simd
import Testing
@testable import MeshViewKit

/// Looking down Z, so +X runs right and +Y up on screen: a label on the X
/// axis prefers to sit below it, where the world's Y is negative.
@Suite("Label arrangement")
struct LabelArrangementTests {

    private static let viewSize = CGSize(width: 400, height: 300)
    private static let labelSize = CGSize(width: 20, height: 10)
    private static let camera = OrbitCamera.alongZ
    private static let onX = RulerLabelAnchor(point: SIMD3(0.3, 0, 0), axis: SIMD3(1, 0, 0), text: "10", opacity: 1)

    private func arrange(_ labels: [RulerLabelAnchor] = [onX], isHidden: (SIMD3<Double>) -> Bool) -> [PlacedLabel] {
        LabelArrangement.arrange(labels, camera: Self.camera, viewSize: Self.viewSize, measure: { _ in Self.labelSize }, isHidden: isHidden)
    }

    private func tickOnScreen(_ label: RulerLabelAnchor = onX) throws -> CGPoint {
        try #require(Self.camera.project(label.point, viewSize: Self.viewSize))
    }

    @Test func withNothingInTheWayALabelSitsBelowItsAxis() throws {
        let placed = try #require(arrange { _ in false }.first)
        #expect(placed.frame.minY > (try tickOnScreen()).y)
        #expect(placed.text == "10" && placed.frame.size == Self.labelSize)
    }

    @Test func whenTheModelCoversBelowTheLabelMovesAbove() throws {
        let placed = try #require(arrange { $0.y < -1e-9 }.first)
        #expect(placed.frame.maxY < (try tickOnScreen()).y)
    }

    @Test func whenTheModelCoversBothSidesTheLabelIsDropped() {
        #expect(arrange { abs($0.y) > 1e-9 }.isEmpty)
    }

    @Test func whenTheModelHidesTheTickTheLabelIsDropped() {
        #expect(arrange { length($0 - Self.onX.point) < 1e-9 }.isEmpty)
    }

    /// Covering one corner is enough: no part of a label sits over the model.
    @Test func oneCoveredCornerIsEnoughToMove() throws {
        let placed = try #require(arrange { $0.x > 0.3 && $0.y < -1e-9 }.first)
        #expect(placed.frame.maxY < (try tickOnScreen()).y)
    }

    @Test func aTickBehindTheCameraHasNoLabel() {
        let behind = RulerLabelAnchor(point: Self.camera.position + Self.camera.direction, axis: SIMD3(1, 0, 0), text: "5", opacity: 1)
        #expect(arrange([behind]) { _ in false }.isEmpty)
    }

    @Test func crowdingLabelsKeepTheFirst() {
        let next = RulerLabelAnchor(point: SIMD3(0.301, 0, 0), axis: SIMD3(1, 0, 0), text: "11", opacity: 1)
        #expect(arrange([Self.onX, next]) { _ in false }.map(\.text) == ["10"])
    }

    @Test func aLabelKeepsItsFade() throws {
        let faded = RulerLabelAnchor(point: SIMD3(0.3, 0, 0), axis: SIMD3(1, 0, 0), text: "10", opacity: 0.5)
        #expect(try #require(arrange([faded]) { _ in false }.first).opacity == 0.5)
    }

    @Test func noLabelsPlaceNone() {
        #expect(arrange([]) { _ in false }.isEmpty)
    }
}
