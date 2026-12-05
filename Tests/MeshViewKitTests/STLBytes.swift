import Foundation

/// Binary STL bytes built in a test, so each case states the triangles it holds.
enum STLBytes {

    /// A binary STL of `triangles`, each three vertices, after an 80-byte header that begins `header`.
    static func binary(_ triangles: [[SIMD3<Float>]], header: String = "", declaredCount: UInt32? = nil) -> Data {
        var data = Data(header.utf8.prefix(80))
        data.append(Data(count: 80 - data.count))
        append(declaredCount ?? UInt32(triangles.count), to: &data)
        for triangle in triangles {
            for value in [SIMD3<Float>.zero] + triangle {                    // the normal, then the vertices
                for coordinate in [value.x, value.y, value.z] { append(coordinate.bitPattern, to: &data) }
            }
            data.append(contentsOf: [0, 0])                                  // attribute bytes
        }
        return data
    }

    private static func append(_ value: UInt32, to data: inout Data) {
        withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
    }

    /// An ASCII STL of `body` lines inside `solid name` … `endsolid name`.
    static func ascii(_ body: [String], name: String = "test") -> Data {
        Data((["solid \(name)"] + body + ["endsolid \(name)"]).joined(separator: "\n").utf8)
    }

    /// One facet of an ASCII STL.
    static func facet(_ a: String, _ b: String, _ c: String) -> [String] {
        ["facet normal 0 0 1", "outer loop", "vertex \(a)", "vertex \(b)", "vertex \(c)", "endloop", "endfacet"]
    }
}
