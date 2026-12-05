import CoreGraphics
import simd
import Testing
@testable import MeshViewKit

/// Looking down Z, so +X runs right and +Y up on screen: a label on the X
/// axis sits below it, where the world's Y is negative.
@Suite("Label arrangement")
struct LabelArrangementTests {

    private static let viewSize = CGSize(width: 400, height: 300)
    private static let labelSize = CGSize(width: 20, height: 10)
    private static let camera = OrbitCamera.alongZ
    private static let xAxis = SIMD3<Double>(1, 0, 0)
    private static let yAxis = SIMD3<Double>(0, 1, 0)
    /// About 19 points apart on screen: each label crowds its neighbour,
    /// every second one doesn't.
    private static let crowdedSpacing = 0.15
    /// About 63 points apart: nothing crowds.
    private static let roomySpacing = 0.5

    private static let onX = label(1, on: xAxis, spacing: 0.3)

    /// A label reading its index, after `prefix` (to tell axes apart).
    private static func label(_ index: Int, on axis: SIMD3<Double>, spacing: Double, prefix: String = "") -> RulerLabelAnchor {
        RulerLabelAnchor(point: axis * (Double(index) * spacing), axis: axis, text: "\(prefix)\(index)", index: index, opacity: 1)
    }

    /// The origin, then each axis's labels outward, as `labelAnchors` orders them.
    private static func ruler(_ indices: ClosedRange<Int>, on axis: SIMD3<Double> = xAxis, spacing: Double) -> [RulerLabelAnchor] {
        [label(0, on: xAxis, spacing: spacing)] + indices.map { label($0, on: axis, spacing: spacing) }
    }

    private func arrange(_ labels: [RulerLabelAnchor] = [onX], isHidden: (SIMD3<Double>) -> Bool = { _ in false }) -> [PlacedLabel] {
        LabelArrangement.arrange(labels, camera: Self.camera, viewSize: Self.viewSize, measure: { _ in Self.labelSize }, isHidden: isHidden)
    }

    // MARK: The model

    @Test func withNothingInTheWayALabelSitsBelowItsAxis() throws {
        let placed = try #require(arrange().first)
        let tick = try #require(Self.camera.project(Self.onX.point, viewSize: Self.viewSize))
        #expect(placed.frame.minY > tick.y)
        #expect(placed.text == "1" && placed.frame.size == Self.labelSize)
    }

    /// Labels never jump to the other side of their axis: covered is gone.
    @Test func aLabelTheModelCoversIsDroppedNotMoved() {
        #expect(arrange { $0.y < -1e-9 }.isEmpty)
    }

    @Test func oneCoveredCornerIsEnoughToDropIt() {
        #expect(arrange { $0.x > 0.3 && $0.y < -1e-9 }.isEmpty)
    }

    @Test func whenTheModelHidesTheTickTheLabelIsDropped() {
        #expect(arrange { length($0 - Self.onX.point) < 1e-9 }.isEmpty)
    }

    @Test func aTickBehindTheCameraHasNoLabel() {
        let behind = RulerLabelAnchor(point: Self.camera.position + Self.camera.direction, axis: Self.xAxis, text: "5", index: 5, opacity: 1)
        #expect(arrange([behind]).isEmpty)
    }

    // MARK: A steady step

    @Test func roomyLabelsAreAllShown() {
        #expect(arrange(Self.ruler(1 ... 4, spacing: Self.roomySpacing)).map(\.text) == ["0", "1", "2", "3", "4"])
    }

    @Test func crowdedLabelsShowEverySecondOne() {
        #expect(arrange(Self.ruler(1 ... 6, spacing: Self.crowdedSpacing)).map(\.text) == ["0", "2", "4", "6"])
    }

    /// A label the model hides leaves its gap; the step doesn't change to fill it.
    @Test func theModelDoesNotChangeTheStep() {
        let hiddenTwo = Self.label(2, on: Self.xAxis, spacing: Self.crowdedSpacing).point
        let shown = arrange(Self.ruler(1 ... 6, spacing: Self.crowdedSpacing)) { length($0 - hiddenTwo) < 1e-9 }
        #expect(shown.map(\.text) == ["0", "4", "6"])
    }

    @Test func eachAxisFindsItsOwnStep() {
        let labels = Self.ruler(1 ... 4, spacing: Self.crowdedSpacing)
            + (1 ... 2).map { Self.label($0, on: Self.yAxis, spacing: Self.roomySpacing, prefix: "y") }
        #expect(Set(arrange(labels).map(\.text)) == ["0", "2", "4", "y1", "y2"])
    }

    /// A ruler receding in perspective: roomy near the origin (31 points
    /// apart), crowded beyond 4 (15 points). Near labels all show; far ones
    /// thin to every second, and the crowding far out doesn't thin the near.
    @Test func crowdingFarOutThinsOnlyTheFarLabels() {
        let near = (1 ... 4).map { RulerLabelAnchor(point: Self.xAxis * (Double($0) * 0.25), axis: Self.xAxis, text: "\($0)", index: $0, opacity: 1) }
        let far = (5 ... 10).map { RulerLabelAnchor(point: Self.xAxis * (1.0 + Double($0 - 4) * 0.12), axis: Self.xAxis, text: "\($0)", index: $0, opacity: 1) }
        let origin = Self.label(0, on: Self.xAxis, spacing: 0)
        #expect(arrange([origin] + near + far).map(\.text) == ["0", "1", "2", "3", "4", "6", "8", "10"])
    }

    /// The case in the owner's screenshots: a whole real ruler, seen low
    /// from the side as there, with nothing in the way, labels every axis.
    @Test @MainActor func aRealRulerLabelsEveryAxisWhenNothingHidesIt() {
        let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))
        let camera = OrbitCamera(yaw: 1.3, pitch: 0.15, zoom: 1)
        let anchors = AxesInputs(mesh: box, zoom: camera.zoom, viewHeight: Self.viewSize.height, style: .standard).content.labels
        let placed = Set(LabelArrangement.arrange(anchors, camera: camera, viewSize: Self.viewSize,
                                                  measure: RulerLabels.size(of:), isHidden: { _ in false }).map(\.text))
        for axis in AxesLayout.axisDirections {
            let texts = Set(anchors.filter { $0.axis == axis && $0.index != 0 }.map(\.text))
            #expect(!placed.isDisjoint(with: texts))
        }
    }

    // MARK: The local step

    private static let row: [Int: CGRect] = Dictionary(uniqueKeysWithValues: (0 ... 6).map {
        ($0, CGRect(x: Double($0) * 19, y: 0, width: 20, height: 10))          // each crowds its neighbour, not the one past it
    })

    @Test func aCrowdedLabelStepsToTheNextClearSpacing() {
        #expect(LabelArrangement.localStep(at: 4, frames: Self.row, upTo: 6) == 2)
    }

    @Test func aMissingNeighbourIsClear() {
        let lone: [Int: CGRect] = [3: CGRect(x: 0, y: 0, width: 20, height: 10)]
        #expect(LabelArrangement.localStep(at: 3, frames: lone, upTo: 3) == 1)
    }

    @Test func aLabelWithNoFrameHasNoStep() {
        #expect(LabelArrangement.localStep(at: 9, frames: Self.row, upTo: 9) == nil)
    }

    /// Only a step that reaches past every stacked neighbour clears, and 1
    /// is no multiple of it, so the label isn't shown.
    @Test func aLabelStackedOnItsNeighboursIsNotShown() throws {
        let stacked: [Int: CGRect] = Dictionary(uniqueKeysWithValues: (0 ... 3).map { ($0, CGRect(x: 0, y: 0, width: 20, height: 10)) })
        let step = try #require(LabelArrangement.localStep(at: 1, frames: stacked, upTo: 1))
        #expect(step == 5)
        #expect(1 % step != 0)
    }

    @Test func noLabelsPlaceNone() {
        #expect(arrange([]).isEmpty)
    }

    @Test func aLabelKeepsItsFade() throws {
        let faded = RulerLabelAnchor(point: SIMD3(0.3, 0, 0), axis: Self.xAxis, text: "10", index: 1, opacity: 0.5)
        #expect(try #require(arrange([faded]).first).opacity == 0.5)
    }

    // MARK: The steps

    @Test func stepsRunOneTwoFive() {
        #expect(LabelArrangement.steps(upTo: 100) == [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000])
    }

    @Test(arguments: [0, -5])
    func noTicksNeedOnlyTheFirstStep(_ largest: Int) {
        #expect(LabelArrangement.steps(upTo: largest) == [1])
    }

    @Test func theLargestIndexStillEnds() {
        #expect(LabelArrangement.steps(upTo: .max).last.map { $0 > 0 } == true)
    }
}
