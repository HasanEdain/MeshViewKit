import Foundation
import Testing
@testable import MeshViewKit

@Suite("Ruler scale")
struct RulerScaleTests {

    private static let minimum = RulerScale.minimumMinorSpacing

    /// A ruler whose minor ticks are `10^exponent` units, from a zoom well
    /// inside that step.
    private func ruler(_ exponent: Int) throws -> RulerScale {
        try #require(RulerScale(pointsPerUnit: Self.minimum / pow(10, Double(exponent)) * 3))
    }

    // MARK: Choosing the step

    @Test(arguments: -6 ... 6)
    func justAboveAThresholdKeepsTheFinerStep(_ exponent: Int) {
        let threshold = Self.minimum / pow(10, Double(exponent))
        #expect(RulerScale(pointsPerUnit: threshold * 1.0001)?.exponent == exponent)
    }

    @Test(arguments: -6 ... 6)
    func justBelowAThresholdStepsCoarser(_ exponent: Int) {
        let threshold = Self.minimum / pow(10, Double(exponent))
        #expect(RulerScale(pointsPerUnit: threshold * 0.9999)?.exponent == exponent + 1)
    }

    @Test func atExactlyTheMinimumTheTicksAreKept() {
        #expect(RulerScale(pointsPerUnit: Self.minimum)?.exponent == 0)
    }

    /// Over a sweep of zooms, minor ticks never come closer than the
    /// minimum, and the next finer step always would.
    @Test func theStepIsAlwaysTheFinestThatClearsTheMinimum() throws {
        for power in stride(from: -8.0, through: 8.0, by: 0.037) {
            let pointsPerUnit = pow(10, power)
            let scale = try #require(RulerScale(pointsPerUnit: pointsPerUnit))
            #expect(scale.minor * pointsPerUnit >= Self.minimum)
            #expect(scale.minor / 10 * pointsPerUnit < Self.minimum)
        }
    }

    @Test func theLabelledSpacingIsTenMinorTicks() throws {
        let scale = try ruler(-2)
        #expect(scale.minor == pow(10, -2))
        #expect(scale.major == pow(10, -1))
    }

    @Test func theLargestFiniteZoomStillHasARuler() {
        #expect(RulerScale(pointsPerUnit: .greatestFiniteMagnitude) != nil)
    }

    // MARK: Bad input

    @Test(arguments: [0, -1, -Double.infinity, .infinity, .nan, .leastNonzeroMagnitude] as [Double])
    func aZoomWithNoUsableRulerHasNone(_ pointsPerUnit: Double) {
        #expect(RulerScale(pointsPerUnit: pointsPerUnit) == nil)
    }

    // MARK: Labels

    @Test func wholeSpacingsHaveNoDecimals() throws {
        let scale = try ruler(0)                      // labelled every 10
        #expect(scale.label(forMajorTick: 3) == "30")
        #expect(scale.label(forMajorTick: -2) == "-20")
        #expect(scale.label(forMajorTick: 1) == "10")
    }

    @Test func aSpacingOfOneHasNoDecimals() throws {
        #expect(try ruler(-1).label(forMajorTick: 7) == "7")
    }

    @Test func fractionalSpacingsShowJustTheDecimalsTheyNeed() throws {
        #expect(try ruler(-2).label(forMajorTick: 3) == "0.3")
        #expect(try ruler(-2).label(forMajorTick: -1) == "-0.1")
        #expect(try ruler(-3).label(forMajorTick: 7) == "0.07")
        #expect(try ruler(-3).label(forMajorTick: 10) == "0.10")
    }

    /// 3 × 0.1 is 0.30000000000000004 in binary; the label still reads 0.3.
    @Test func labelsDoNotShowFloatingPointNoise() throws {
        #expect(try ruler(-2).label(forMajorTick: 3) == "0.3")
        #expect(try ruler(-2).label(forMajorTick: 29) == "2.9")
    }

    @Test(arguments: [-3, 0, 2])
    func theOriginAlwaysReadsZero(_ exponent: Int) throws {
        #expect(try ruler(exponent).label(forMajorTick: 0) == "0")
    }

    @Test func largeSpacingsReadInFull() throws {
        #expect(try ruler(2).label(forMajorTick: 4) == "4000")
    }

    @Test func labelsUseAPointWhateverTheLocale() throws {
        #expect(try ruler(-2).label(forMajorTick: 5).contains("."))
    }

    @Test(arguments: [Int.max, Int.min])
    func theFarthestTicksStillHaveLabels(_ index: Int) throws {
        let label = try ruler(0).label(forMajorTick: index)
        #expect(!label.isEmpty)
        #expect(label.hasPrefix("-") == (index < 0))
    }
}
