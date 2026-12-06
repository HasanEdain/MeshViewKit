import simd
import Testing
@testable import MeshViewKit

@Suite("Ruler label anchors")
struct RulerLabelAnchorTests {

    private static let viewHeight = 360.0
    private static let tolerance = 1e-9

    /// A 20 × 10 × 6 box from the origin, so the axes run along its edges.
    private static let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))

    private func layout(_ mesh: MeshV1 = box, zoom: Double = 1) throws -> AxesLayout {
        var camera = OrbitCamera.home
        camera.zoom = zoom
        return try #require(AxesLayout(placement: ModelPlacement(mesh), camera: camera, viewHeight: Self.viewHeight))
    }

    @Test func theOriginComesFirstAndReadsZero() throws {
        let first = try #require(try layout().labelAnchors(.standard).first)
        #expect(first.text == "0")
        #expect(length(first.point - (try layout()).placement.viewPoint(.zero)) < Self.tolerance)
    }

    @Test func zeroAppearsOnce() throws {
        #expect(try layout().labelAnchors(.standard).filter { $0.text == "0" }.count == 1)
    }

    @Test func labelsSitOnLabelledTicksOnly() throws {
        let layout = try layout()
        let origin = layout.placement.viewPoint(.zero)
        for anchor in layout.labelAnchors(.standard) {
            let steps = dot(anchor.point - origin, anchor.axis) / (layout.ruler.major * layout.placement.scale)
            #expect(abs(steps - steps.rounded()) < 1e-6)
            #expect(anchor.text == layout.ruler.label(forMajorTick: Int(steps.rounded())))
        }
    }

    @Test func everyAxisIsLabelled() throws {
        let axes = Set(try layout().labelAnchors(.standard).dropFirst().map { [$0.axis.x, $0.axis.y, $0.axis.z] })
        #expect(axes == [[1, 0, 0], [0, 1, 0], [0, 0, 1]])
    }

    @Test func labelsNearTheOriginComeFirst() throws {
        let layout = try layout()
        let origin = layout.placement.viewPoint(.zero)
        let distances = layout.labelAnchors(.standard).map { length($0.point - origin) }
        // Labels the same step out on different axes tie, up to rounding.
        #expect(zip(distances, distances.dropFirst()).allSatisfy { $0 <= $1 + Self.tolerance })
    }

    @Test func labelsFadeWithTheirTicks() throws {
        let layout = try layout()
        for anchor in layout.labelAnchors(.standard) {
            let band = try #require(AxesFade.band(distance: length(anchor.point), reach: layout.reach))
            #expect(anchor.opacity == AxesFade.opacity(band: band))
        }
    }

    @Test func hiddenAxesHaveNoLabels() throws {
        #expect(try layout().labelAnchors(AxesStyleV1(showsAxes: false)).isEmpty)
    }

    @Test func aModelFarFromItsOriginHasNoLabels() throws {
        let far = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(1_000, 1_000, 1_000), max: SIMD3(1_001, 1_001, 1_001)))
        #expect(try layout(far).labelAnchors(.standard).isEmpty)
    }

    @Test func zoomingInLabelsAFinerSpacing() throws {
        let near = try layout(zoom: 20).labelAnchors(.standard).dropFirst().first?.text
        let far = try layout(zoom: 1).labelAnchors(.standard).dropFirst().first?.text
        #expect(near != far)
    }

    @Test func theInputsCarryTheLabels() {
        #expect(!AxesInputs(mesh: Self.box, camera: .home, viewHeight: Self.viewHeight, style: .standard).content.labels.isEmpty)
        #expect(AxesInputs(mesh: MeshV1(), camera: .home, viewHeight: Self.viewHeight, style: .standard).content.labels.isEmpty)
    }
}
