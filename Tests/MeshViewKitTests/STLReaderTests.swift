import Foundation
import simd
import Testing
@testable import MeshViewKit

@Suite("Reading STL")
struct STLReaderTests {

    private static let unit = TriangleV1(SIMD3(0, 0, 0), SIMD3(1, 0, 0), SIMD3(0, 1, 0))

    private func read(_ data: Data) -> Result<MeshV1, STLReadErrorV1> {
        Result { () throws(STLReadErrorV1) in try STLReaderV1.mesh(from: data) }
    }

    // MARK: Telling the format

    @Test func shorterThanABinaryPrefixIsASCII() {
        #expect(STLFormat.detect(data: Data(count: BinarySTLLayout.prefixSize - 1)) == .ascii)
    }

    @Test func aLengthThatFitsTheCountIsBinaryEvenAfterSolid() {
        #expect(STLFormat.detect(data: STLBytes.binary([[.zero, .zero, .zero]], header: "solid x")) == .binary)
        #expect(STLFormat.detect(data: STLBytes.binary([])) == .binary)
    }

    @Test func aLengthOneByteOffIsASCII() {
        var data = STLBytes.binary([[.zero, .zero, .zero]])
        data.append(0)
        #expect(STLFormat.detect(data: data) == .ascii)
        #expect(STLFormat.detect(data: data.dropLast(2)) == .ascii)
    }

    @Test func aHugeDeclaredCountDoesntOverflow() {
        #expect(STLFormat.detect(data: STLBytes.binary([], declaredCount: .max)) == .ascii)
    }

    // MARK: ASCII

    @Test func anASCIIFacetIsATriangle() {
        #expect(read(STLBytes.ascii(STLBytes.facet("0 0 0", "1 0 0", "0 1 0"))) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test func asciiNumbersMayBeSignedOrExponents() throws {
        let mesh = try read(STLBytes.ascii(STLBytes.facet("-1.5 2e-3 +4", "1E2 0 0", "0 1 0"))).get()
        #expect(mesh.triangles.first?.a == SIMD3(-1.5, 0.002, 4))
        #expect(mesh.triangles.first?.b == SIMD3(100, 0, 0))
    }

    @Test func anEmptySolidIsAnEmptyMesh() {
        #expect(read(STLBytes.ascii([])) == .success(MeshV1()))
    }

    @Test func leadingSpaceCRLFAndANonASCIINameAreRead() {
        let text = "  \n" + String(decoding: STLBytes.ascii(STLBytes.facet("0 0 0", "1 0 0", "0 1 0"), name: "Würfel"), as: UTF8.self)
        let crlf = Data(text.replacingOccurrences(of: "\n", with: "\r\n").utf8)
        #expect(read(crlf) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test(arguments: ["0 0", "0 0 0 0", "0 x 0", "nan 0 0", "inf 0 0", ""])
    func aVertexThatIsntThreeFiniteNumbersIsMalformedAtItsLine(_ coordinates: String) {
        // Line 1 is `solid`, 2 `facet`, 3 `outer loop`, 4 the first vertex.
        #expect(read(STLBytes.ascii(STLBytes.facet(coordinates, "1 0 0", "0 1 0"))) == .failure(.malformedVertex(line: 4)))
    }

    @Test func verticesThatDontMakeWholeTrianglesFail() {
        let body = STLBytes.facet("0 0 0", "1 0 0", "0 1 0") + ["vertex 1 1 1"]
        #expect(read(STLBytes.ascii(body)) == .failure(.vertexCountNotMultipleOfThree(4)))
    }

    @Test(arguments: [Data("hello".utf8), Data([0x73, 0x6F, 0x6C, 0x69, 0x64, 0xFF]), Data(" endsolid".utf8)])
    func textNotBeginningWithSolidOrNotUTF8IsNotSTL(_ data: Data) {
        #expect(read(data) == .failure(.notSTL))
    }

    @Test func noBytesIsEmpty() {
        #expect(read(Data()) == .failure(.empty))
    }

    // MARK: Binary

    @Test func aBinaryTriangleIsReadIgnoringItsNormal() {
        let data = STLBytes.binary([[SIMD3(0, 0, 0), SIMD3(1, 0, 0), SIMD3(0, 1, 0)]])
        #expect(read(data) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test func noBinaryTrianglesIsAnEmptyMesh() {
        #expect(read(STLBytes.binary([])) == .success(MeshV1()))
    }

    @Test func aBinarySliceIsReadFromItsOwnStart() {
        let data = Data([1, 2, 3]) + STLBytes.binary([[SIMD3(0, 0, 0), SIMD3(1, 0, 0), SIMD3(0, 1, 0)]])
        #expect(read(data.dropFirst(3)) == .success(MeshV1(triangles: [Self.unit])))
    }

    @Test(arguments: [Float.nan, .infinity, -.infinity])
    func aNonFiniteBinaryVertexFailsWithItsTriangle(_ value: Float) {
        let good: [SIMD3<Float>] = [.zero, SIMD3(1, 0, 0), SIMD3(0, 1, 0)]
        let data = STLBytes.binary([good, [.zero, SIMD3(value, 0, 0), .zero]])
        #expect(read(data) == .failure(.nonFiniteVertex(triangle: 1)))
    }

    @Test func aBinaryShorterThanItsCountIsTruncated() {
        let data = STLBytes.binary([[.zero, .zero, .zero]], declaredCount: 2)
        #expect(throws: STLReadErrorV1.truncated) { try BinarySTLParser.parse(data) }
        #expect(throws: STLReadErrorV1.truncated) { try BinarySTLParser.parse(Data(count: BinarySTLLayout.headerSize)) }
    }

    // MARK: Files

    @Test func aMissingFileIsUnreadable() {
        let missing = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).stl")
        #expect(throws: STLReadErrorV1.unreadableFile) { try STLReaderV1.mesh(contentsOf: missing) }
    }

    /// OpenSCAD 2026.10.31's own export of `CubeAndSphere.scad`, both ways.
    @Test func openSCADsASCIIAndBinaryExportsReadAsTheSameMesh() throws {
        let ascii = try STLReaderV1.mesh(contentsOf: try #require(Self.resource("CubeAndSphere.ascii.stl")))
        let binary = try STLReaderV1.mesh(contentsOf: try #require(Self.resource("CubeAndSphere.binary.stl")))
        #expect(ascii.triangleCount == 72)
        #expect(binary.triangleCount == 72)
        #expect(ascii.boundingBox.min.x == 0 && ascii.boundingBox.max.z == 10)
        for (left, right) in zip(ascii.triangles, binary.triangles) {
            // The binary file holds floats; the text, the same values printed.
            for (p, q) in [(left.a, right.a), (left.b, right.b), (left.c, right.c)] {
                #expect(simd.length(p - q) < 1e-5)
            }
        }
    }

    private static func resource(_ name: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Resources")
    }

    @Test func noMessageCarriesAPathOrTheFilesText() {
        let errors: [STLReadErrorV1] = [.unreadableFile, .empty, .notSTL, .truncated, .malformedVertex(line: 7),
                                        .vertexCountNotMultipleOfThree(4), .nonFiniteVertex(triangle: 0)]
        for error in errors {
            #expect(error.errorDescription?.contains("/") == false)
        }
        #expect(STLReadErrorV1.nonFiniteVertex(triangle: 0).errorDescription?.contains("triangle 1") == true)
    }
}
