import Testing
@testable import MeshViewKit

@Suite("Axes fade")
struct AxesFadeTests {

    static let reach = 12.0

    @Test func theTargetIsOpaque() {
        #expect(AxesFade.band(distance: 0, reach: Self.reach) == 0)
    }

    @Test func theOpaqueShareStaysOpaque() {
        #expect(AxesFade.band(distance: Self.reach * AxesFade.opaqueFraction, reach: Self.reach) == 0)
    }

    @Test func justPastTheOpaqueShareTheFadeBegins() {
        #expect(AxesFade.band(distance: Self.reach * AxesFade.opaqueFraction + 0.01, reach: Self.reach) == 1)
    }

    @Test func justInsideTheReachIsTheFaintestBand() {
        #expect(AxesFade.band(distance: Self.reach - 1e-9, reach: Self.reach) == AxesFade.bandCount - 1)
    }

    @Test(arguments: [AxesFadeTests.reach, AxesFadeTests.reach * 2, .infinity])
    func atOrBeyondTheReachNothingIsDrawn(_ distance: Double) {
        #expect(AxesFade.band(distance: distance, reach: Self.reach) == nil)
    }

    @Test(arguments: [0.0, -1, .nan])
    func noReachDrawsNothing(_ reach: Double) {
        #expect(AxesFade.band(distance: 0, reach: reach) == nil)
    }

    @Test func aNegativeDistanceIsNotADistance() {
        #expect(AxesFade.band(distance: -1, reach: Self.reach) == nil)
    }

    @Test func bandsGrowNeverShrinkOutward() throws {
        var last = 0
        for step in 0 ..< 1_000 {
            let band = try #require(AxesFade.band(distance: Self.reach * Double(step) / 1_000, reach: Self.reach))
            #expect(band >= last)
            last = band
        }
        #expect(last == AxesFade.bandCount - 1)
    }

    @Test func opacityFallsFromOneByEqualStepsAndNeverReachesZero() {
        #expect(AxesFade.opacity(band: 0) == 1)
        let step = 1 / Double(AxesFade.bandCount)
        for band in 1 ..< AxesFade.bandCount {
            #expect(abs(AxesFade.opacity(band: band - 1) - AxesFade.opacity(band: band) - step) < 1e-12)
        }
        #expect(AxesFade.opacity(band: AxesFade.bandCount - 1) > 0)
    }
}
