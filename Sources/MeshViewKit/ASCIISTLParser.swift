import Foundation

/// Reads ASCII STL: UTF-8 text beginning with `solid`, whose `vertex` lines,
/// taken three at a time, are the triangles. The `facet normal` lines are
/// ignored (`TriangleV1` recomputes normals); a solid with no facets is an
/// empty mesh. The bytes are scanned by `ASCIISTLScanner`, not split into
/// `Character` lines, which cost 427 ms on OpenSCAD's 11,180-triangle
/// export (`ReadSpeedSpike`).
nonisolated enum ASCIISTLParser {

    static let solidKeyword = "solid"
    static let vertexKeyword = "vertex"

    static func parse(_ data: Data) throws(STLReadErrorV1) -> MeshV1 {
        let bytes = [UInt8](data)
        guard String(validating: bytes, as: UTF8.self) != nil,
              let found = bytes.withUnsafeBufferPointer(ASCIISTLScanner.vertices(in:)) else { throw .notSTL }
        var triangles: [TriangleV1] = []
        triangles.reserveCapacity(found.count / 3)
        var pending: [SIMD3<Double>] = []
        pending.reserveCapacity(3)
        for vertex in found {
            guard case .point(let point) = vertex.reading else { throw .malformedVertex(line: vertex.line) }
            pending.append(point)
            if pending.count == 3 {
                triangles.append(TriangleV1(pending[0], pending[1], pending[2]))
                pending.removeAll(keepingCapacity: true)
            }
        }
        guard pending.isEmpty else { throw .vertexCountNotMultipleOfThree(found.count) }
        return MeshV1(triangles: triangles)
    }
}
