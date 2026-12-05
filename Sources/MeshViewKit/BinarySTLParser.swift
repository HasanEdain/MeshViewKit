import Foundation

/// Reads binary STL (`BinarySTLLayout`). Each triangle's stored normal is
/// skipped (`TriangleV1` recomputes it), as are its attribute bytes.
nonisolated enum BinarySTLParser {

    static func parse(_ data: Data) throws(STLReadErrorV1) -> MeshV1 {
        guard let count = data.readUInt32LE(at: BinarySTLLayout.headerSize),
              data.count >= BinarySTLLayout.length(triangleCount: count) else { throw .truncated }
        var triangles: [TriangleV1] = []
        triangles.reserveCapacity(Int(count))
        for index in 0 ..< Int(count) {
            let start = BinarySTLLayout.prefixSize + index * BinarySTLLayout.bytesPerTriangle
            let first = start + 3 * BinarySTLLayout.floatSize        // after the normal
            guard let a = vertex(in: data, at: first),
                  let b = vertex(in: data, at: first + 3 * BinarySTLLayout.floatSize),
                  let c = vertex(in: data, at: first + 6 * BinarySTLLayout.floatSize) else {
                throw .nonFiniteVertex(triangle: index)
            }
            triangles.append(TriangleV1(a, b, c))
        }
        return MeshV1(triangles: triangles)
    }

    /// The vertex at `offset`, or `nil` when a coordinate isn't finite. The
    /// length was checked above, so every read is in range.
    private static func vertex(in data: Data, at offset: Int) -> SIMD3<Double>? {
        let size = BinarySTLLayout.floatSize
        guard let x = data.readFloatLE(at: offset), let y = data.readFloatLE(at: offset + size),
              let z = data.readFloatLE(at: offset + 2 * size),
              x.isFinite, y.isFinite, z.isFinite else { return nil }
        return SIMD3(Double(x), Double(y), Double(z))
    }
}
