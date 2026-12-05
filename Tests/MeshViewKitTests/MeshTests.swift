import Testing
@testable import MeshViewKit

@Suite("Mesh geometry")
struct MeshTests {

    @Test func theBoxHoldsEveryVertex() {
        let mesh = MeshV1(triangles: [
            TriangleV1(SIMD3(-1, 2, 0), SIMD3(3, 0, 0), SIMD3(0, 0, 5)),
            TriangleV1(SIMD3(0, -4, 0), SIMD3(0, 0, -2), SIMD3(1, 1, 1)),
        ])
        #expect(mesh.boundingBox == BoundingBoxV1(min: SIMD3(-1, -4, -2), max: SIMD3(3, 2, 5)))
        #expect(mesh.boundingBox.size == SIMD3(4, 6, 7))
        #expect(mesh.boundingBox.center == SIMD3(1, -1, 1.5))
        #expect(mesh.triangleCount == 2)
    }

    @Test func anEmptyMeshHasAnEmptyBoxOfNoSize() {
        let box = MeshV1().boundingBox
        #expect(box.isEmpty)
        #expect(box.size == .zero)
        #expect(box.center == .zero)
    }

    @Test func aSinglePointIsABoxOfNoSizeButNotEmpty() {
        let box = BoundingBoxV1.empty.union(with: SIMD3(1, 2, 3))
        #expect(!box.isEmpty)
        #expect(box.size == .zero)
        #expect(box.center == SIMD3(1, 2, 3))
    }

    @Test func theNormalFollowsTheWinding() {
        let up = TriangleV1(SIMD3(0, 0, 0), SIMD3(2, 0, 0), SIMD3(0, 2, 0))
        #expect(up.normal == SIMD3(0, 0, 1))
        #expect(TriangleV1(up.a, up.c, up.b).normal == SIMD3(0, 0, -1))
    }

    @Test func aTriangleWithNoAreaHasNoNormal() {
        #expect(TriangleV1(SIMD3(0, 0, 0), SIMD3(1, 1, 1), SIMD3(2, 2, 2)).normal == .zero)
        #expect(TriangleV1(.zero, .zero, .zero).normal == .zero)
    }
}
