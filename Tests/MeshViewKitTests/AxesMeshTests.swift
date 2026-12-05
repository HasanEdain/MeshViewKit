import simd
import Testing
@testable import MeshViewKit

@Suite("Axes mesh")
struct AxesMeshTests {

    private static let bar = AxesSegment(start: SIMD3(1, 2, 3), end: SIMD3(4, 6, 3), width: 0.2, part: .grid, band: 2)

    @Test func aBarIsEightCornersAndTwelveTriangles() {
        let mesh = AxesMesh([Self.bar])
        #expect(mesh.positions.count == 8)
        #expect(mesh.indices.count == 36)
        #expect(mesh.materials.count == 12)
    }

    @Test func barsFollowOneAnother() {
        let mesh = AxesMesh([Self.bar, Self.bar])
        #expect(mesh.positions.count == 16)
        #expect(mesh.indices.suffix(36).allSatisfy { $0 >= 8 && $0 < 16 })
    }

    @Test func noSegmentsIsAnEmptyMesh() {
        let mesh = AxesMesh([])
        #expect(mesh.positions.isEmpty && mesh.indices.isEmpty && mesh.materials.isEmpty)
    }

    @Test(arguments: [SIMD3<Double>(1, 2, 3), SIMD3(.infinity, 0, 0), SIMD3(.nan, 0, 0)])
    func aSegmentWithNoUsableLengthAddsNothing(_ end: SIMD3<Double>) {
        let segment = AxesSegment(start: SIMD3(1, 2, 3), end: end, width: 1, part: .axes, band: 0)
        #expect(AxesMesh([segment]).positions.isEmpty)
    }

    @Test func everyTriangleNamesItsPartAndBand() {
        #expect(AxesMesh([Self.bar]).materials.allSatisfy { $0 == UInt32(AxesMesh.materialIndex(part: .grid, band: 2)) })
    }

    @Test func materialIndicesAreDistinctAndInRange() {
        let all = AxesSegment.Part.allCases.flatMap { part in (0 ..< AxesFade.bandCount).map { AxesMesh.materialIndex(part: part, band: $0) } }
        #expect(Set(all).count == AxesMesh.materialCount)
        #expect(all.allSatisfy { (0 ..< AxesMesh.materialCount).contains($0) })
    }

    @Test(arguments: [SIMD3<Double>(1, 0, 0), SIMD3(0, 1, 0), SIMD3(0, 0, 1), SIMD3(0.95, 0.1, 0.3)])
    func everyFaceIsWoundOutward(_ direction: SIMD3<Double>) {
        let segment = AxesSegment(start: .zero, end: normalize(direction) * 5, width: 0.4, part: .axes, band: 0)
        let mesh = AxesMesh([segment])
        let corners = mesh.positions.map { SIMD3<Double>($0) }
        let middle = corners.reduce(.zero, +) / Double(corners.count)
        for triangle in stride(from: 0, to: mesh.indices.count, by: 3) {
            let a = corners[Int(mesh.indices[triangle])], b = corners[Int(mesh.indices[triangle + 1])], c = corners[Int(mesh.indices[triangle + 2])]
            #expect(dot(cross(b - a, c - a), (a + b + c) / 3 - middle) > 0)
        }
    }

    @Test func theBarIsAsWideAsItsSegment() {
        let mesh = AxesMesh([AxesSegment(start: .zero, end: SIMD3(0, 0, 5), width: 0.4, part: .axes, band: 0)])
        for corner in mesh.positions {
            #expect(abs(length(SIMD2<Double>(Double(corner.x), Double(corner.y))) - 0.2 * 2.0.squareRoot()) < 1e-6)
        }
    }
}
