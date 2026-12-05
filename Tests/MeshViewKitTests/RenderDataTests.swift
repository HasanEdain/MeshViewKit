import simd
import Testing
@testable import MeshViewKit

@Suite("What RealityKit draws")
struct RenderDataTests {

    @Test func eachCornerIsAPositionWithItsFacesNormal() {
        let triangle = TriangleV1(SIMD3(0, 0, 0), SIMD3(2, 0, 0), SIMD3(0, 2, 0))
        let data = MeshV1(triangles: [triangle, TriangleV1(triangle.a, triangle.c, triangle.b)]).renderData
        #expect(data.positions == [SIMD3(0, 0, 0), SIMD3(2, 0, 0), SIMD3(0, 2, 0), SIMD3(0, 0, 0), SIMD3(0, 2, 0), SIMD3(2, 0, 0)])
        #expect(data.normals == Array(repeating: SIMD3(0, 0, 1), count: 3) + Array(repeating: SIMD3(0, 0, -1), count: 3))
        #expect(data.indices == [0, 1, 2, 3, 4, 5])
    }

    @Test func anEmptyMeshDrawsNothing() {
        let data = MeshV1().renderData
        #expect(data.positions.isEmpty && data.normals.isEmpty && data.indices.isEmpty)
    }

    @Test func theFittingRadiusHalvesTheBoxDiagonal() {
        let mesh = MeshV1(triangles: [TriangleV1(SIMD3(0, 0, 0), SIMD3(3, 0, 0), SIMD3(0, 4, 12))])
        #expect(mesh.fittingRadius == 6.5)
    }

    @Test(arguments: [MeshV1(), MeshV1(triangles: [TriangleV1(SIMD3(1, 1, 1), SIMD3(1, 1, 1), SIMD3(1, 1, 1))])])
    func aMeshWithNoExtentFitsAsSizeOne(_ mesh: MeshV1) {
        #expect(mesh.fittingRadius == 1)
    }
}
