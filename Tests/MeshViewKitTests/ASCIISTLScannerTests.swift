import Foundation
import Testing
@testable import MeshViewKit

/// The byte scanner reads ASCII STL as splitting it into `Character` lines
/// did: the same lines, numbered the same, the same fields.
@Suite("ASCII STL scanner")
struct ASCIISTLScannerTests {

    private static let unit = TriangleV1(.zero, SIMD3(1, 0, 0), SIMD3(0, 1, 0))
    private static let facet = STLBytes.facet("0 0 0", "1 0 0", "0 1 0")

    private func read(_ text: String) -> Result<MeshV1, STLReadErrorV1> {
        Result { () throws(STLReadErrorV1) in try ASCIISTLParser.parse(Data(text.utf8)) }
    }

    private func solid(_ body: [String], separator: String) -> String {
        (["solid test"] + body + ["endsolid test"]).joined(separator: separator)
    }

    /// Every line break `Character.isNewline` knows, `\r\n` counted once:
    /// the first vertex is line 4 whichever is used.
    @Test(arguments: ["\n", "\r\n", "\r", "\u{0B}", "\u{0C}", "\u{85}", "\u{2028}", "\u{2029}"])
    func everyLineBreakCountsOnce(_ separator: String) {
        let body = STLBytes.facet("0 x 0", "1 0 0", "0 1 0")
        #expect(read(solid(body, separator: separator)) == .failure(.malformedVertex(line: 4)))
        #expect(read(solid(Self.facet, separator: separator)) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test func tabsAndRunsOfSpacesSeparateFields() {
        let body = ["facet normal 0 0 1", "outer loop", "\tvertex\t0  0\t 0", "vertex 1 0 0   ", "  vertex 0 1 0", "endloop", "endfacet"]
        #expect(read(solid(body, separator: "\n")) == .success(MeshV1(triangles: [Self.unit])))
    }

    /// Non-ASCII spaces split fields too, as `Character.isWhitespace` says.
    @Test func aVertexLineWithNonASCIISpacesIsRead() {
        let body = ["vertex\u{00A0}0\u{2003}0 0", "vertex 1 0 0", "vertex 0 1 0"]
        #expect(read(solid(body, separator: "\n")) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test(arguments: ["vertex 0 0 0 é", "vertex 0 0 é", "vertéx 0 0 0"])
    func aVertexLineWithOtherNonASCIIIsReadAsText(_ line: String) {
        let result = read(solid([line, "vertex 1 0 0", "vertex 0 1 0"], separator: "\n"))
        if line.hasPrefix("vertéx") {
            #expect(result == .failure(.vertexCountNotMultipleOfThree(2)))           // not a vertex line at all
        } else {
            #expect(result == .failure(.malformedVertex(line: 2)))
        }
    }

    @Test func aWordThatOnlyBeginsWithVertexIsNotAVertex() {
        #expect(read(solid(["vertexes 0 0 0"] + Self.facet, separator: "\n")) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test func aBlankLineAndAFileWithoutAFinalBreakAreFine() {
        #expect(read("solid test\n\n" + Self.facet.joined(separator: "\n")) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test(arguments: ["", "   ", "\n\n", "soli", "Solid test"])
    func textThatDoesntBeginWithSolidIsNotSTL(_ text: String) {
        #expect(read(text) == .failure(.notSTL))
    }

    @Test func solidAloneIsAnEmptyMesh() {
        #expect(read("solid") == .success(MeshV1()))
    }
}
