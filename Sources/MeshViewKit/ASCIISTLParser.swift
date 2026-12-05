import Foundation

/// Reads ASCII STL: UTF-8 text beginning with `solid`, whose `vertex` lines,
/// taken three at a time, are the triangles. The `facet normal` lines are
/// ignored (`TriangleV1` recomputes normals); a solid with no facets is an
/// empty mesh.
nonisolated enum ASCIISTLParser {

    static let solidKeyword = "solid"
    static let vertexKeyword = "vertex"

    static func parse(_ data: Data) throws(STLReadErrorV1) -> MeshV1 {
        guard let text = String(data: data, encoding: .utf8),
              text.drop(while: \.isWhitespace).hasPrefix(solidKeyword) else { throw .notSTL }
        var triangles: [TriangleV1] = []
        var pending: [SIMD3<Double>] = []
        var vertices = 0
        // "\r\n" is one `Character`, so splitting on "\n" alone would leave a
        // CRLF file one line; any newline breaks, counted as an editor shows them.
        for (index, line) in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).enumerated() {
            let fields = line.split(whereSeparator: \.isWhitespace)
            guard fields.first == Substring(vertexKeyword) else { continue }
            guard fields.count == 4,
                  let x = Double(fields[1]), let y = Double(fields[2]), let z = Double(fields[3]),
                  x.isFinite, y.isFinite, z.isFinite else { throw .malformedVertex(line: index + 1) }
            pending.append(SIMD3(x, y, z))
            vertices += 1
            if pending.count == 3 {
                triangles.append(TriangleV1(pending[0], pending[1], pending[2]))
                pending.removeAll(keepingCapacity: true)
            }
        }
        guard pending.isEmpty else { throw .vertexCountNotMultipleOfThree(vertices) }
        return MeshV1(triangles: triangles)
    }
}
