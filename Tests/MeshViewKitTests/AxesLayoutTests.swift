import simd
import Testing
@testable import MeshViewKit

@Suite("Axes layout")
struct AxesLayoutTests {

    private static let viewHeight = 360.0
    private static let tolerance = 1e-9

    /// A 20 × 10 × 6 box from the origin, so the axes run along its edges.
    private static let box = MeshV1(triangles: PreviewMeshes.box(min: .zero, max: SIMD3(20, 10, 6)))

    private func layout(_ mesh: MeshV1 = box, zoom: Double = 1, viewHeight: Double = viewHeight) throws -> AxesLayout {
        var camera = OrbitCamera.home
        camera.zoom = zoom
        return try #require(AxesLayout(placement: ModelPlacement(mesh), camera: camera, viewHeight: viewHeight))
    }

    private func isAlong(_ segment: AxesSegment, _ axis: SIMD3<Double>) -> Bool {
        length(cross(normalize(segment.end - segment.start), axis)) < Self.tolerance
    }

    /// Whether `segment` is `points` wide on screen: how an axis's pieces
    /// and its ticks are told apart.
    private func isWide(_ segment: AxesSegment, _ points: Double, in layout: AxesLayout) -> Bool {
        abs(segment.width * layout.pointsPerViewUnit - points) < Self.tolerance
    }

    // MARK: What the style asks for

    @Test func theStandardStyleDrawsAxesAndGrid() throws {
        let parts = Set(try layout().segments(.standard).map(\.part))
        #expect(parts == [.axes, .grid])
    }

    @Test func axesOnlyHasNoGrid() throws {
        #expect(try layout().segments(AxesStyleV1(showsGrid: false)).allSatisfy { $0.part == .axes })
    }

    @Test func gridOnlyHasNoAxes() throws {
        #expect(try layout().segments(AxesStyleV1(showsAxes: false)).allSatisfy { $0.part == .grid })
    }

    @Test func hiddenDrawsNothing() throws {
        #expect(try layout().segments(.hidden).isEmpty)
    }

    // MARK: Where things go

    @Test func everythingIsWithinTheReach() throws {
        let layout = try layout()
        for segment in layout.segments(.standard) {
            #expect(length(segment.start) <= layout.reach + Self.tolerance)
            #expect(length(segment.end) <= layout.reach + Self.tolerance)
        }
    }

    /// The axes run through the model's origin, not the view's center.
    @Test func theAxesPassThroughTheModelsOrigin() throws {
        let layout = try layout()
        let origin = layout.placement.viewPoint(.zero)
        let axisPieces = layout.segments(AxesStyleV1(showsGrid: false)).filter { isWide($0, AxesLayout.axisWidth, in: layout) }
        #expect(!axisPieces.isEmpty)
        for piece in axisPieces {
            let direction = normalize(piece.end - piece.start)
            #expect(length(cross(piece.start - origin, direction)) < Self.tolerance)
        }
    }

    @Test func theGridLiesOnTheModelsXYPlane() throws {
        let layout = try layout()
        let planeZ = layout.placement.viewPoint(.zero).z
        for segment in layout.segments(AxesStyleV1(showsAxes: false)) {
            #expect(abs(segment.start.z - planeZ) < Self.tolerance && abs(segment.end.z - planeZ) < Self.tolerance)
        }
    }

    @Test func gridLinesAreOneLabelledSpacingApart() throws {
        let layout = try layout()
        let spacing = layout.ruler.major * layout.placement.scale
        let steps = layout.segments(AxesStyleV1(showsAxes: false)).filter { isAlong($0, SIMD3(0, 1, 0)) }
            .map { ($0.start.x - layout.placement.viewPoint(.zero).x) / spacing }
        #expect(Set(steps.map { $0.rounded() }).count > 2)
        #expect(steps.allSatisfy { abs($0 - $0.rounded()) < 1e-6 })
    }

    @Test func theGridSkipsItsLinesThroughTheOriginUnderTheAxes() throws {
        let layout = try layout()
        let originX = layout.placement.viewPoint(.zero).x
        let throughOrigin: (AxesSegment) -> Bool = { self.isAlong($0, SIMD3(0, 1, 0)) && abs($0.start.x - originX) < Self.tolerance }
        #expect(!layout.segments(.standard).filter { $0.part == .grid }.contains(where: throughOrigin))
        #expect(layout.segments(AxesStyleV1(showsAxes: false)).contains(where: throughOrigin))
    }

    /// Ticks the near clip plane cuts short are left out.
    @Test func everyTenthTickIsLonger() throws {
        let layout = try layout()
        let clipDepth = OrbitCamera.home.distance * NearClipPlane.depthPerCameraDistance + Self.tolerance
        let ticks = layout.segments(AxesStyleV1(showsGrid: false)).filter {
            !isWide($0, AxesLayout.axisWidth, in: layout)
                && OrbitCamera.home.depth(of: $0.start) > clipDepth && OrbitCamera.home.depth(of: $0.end) > clipDepth
        }
        let lengths = Set(ticks.map { (length($0.end - $0.start) * layout.pointsPerViewUnit * 1e6).rounded() / 1e6 })
        #expect(lengths == Set([AxesLayout.minorTickLength, AxesLayout.majorTickLength]))
    }

    @Test func widthsAreTheirPointsOnScreen() throws {
        let layout = try layout()
        let widths = Set(layout.segments(.standard).map { ($0.width * layout.pointsPerViewUnit * 1e6).rounded() / 1e6 })
        #expect(widths == Set([AxesLayout.axisWidth, AxesLayout.gridWidth, AxesLayout.tickWidth]))
    }

    @Test func zoomingInStepsTheRulerFiner() throws {
        #expect(try layout(zoom: 20).ruler.exponent < layout(zoom: 1).ruler.exponent)
    }

    // MARK: Far away and too many

    @Test func aModelFarFromItsOriginShowsNoAxes() throws {
        let far = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(1_000, 1_000, 1_000), max: SIMD3(1_001, 1_001, 1_001)))
        #expect(try layout(far).segments(AxesStyleV1(showsGrid: false)).isEmpty)
    }

    @Test func aModelFarFromItsOriginStillHasItsGridIfThePlaneIsNear() throws {
        let raised = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(1_000, 1_000, 0), max: SIMD3(1_001, 1_001, 1)))
        #expect(try !layout(raised).segments(AxesStyleV1(showsAxes: false)).isEmpty)
    }

    /// A view so tall the ruler would need more lines than the backstop
    /// allows skips the ticks and grid, but still draws the axes.
    @Test func overTheBackstopTicksAndGridAreSkipped() throws {
        let segments = try layout(viewHeight: 1e7).segments(.standard)
        #expect(!segments.isEmpty)
        #expect(segments.allSatisfy { $0.part == .axes && $0.width > 0 })
        #expect(segments.count <= 3 * (2 * Int(AxesLayout.piecesPerReach) + 1))
    }

    /// Its size overflows when squared, so it has no fitting radius and no
    /// ruler: no axes, and no crash.
    @Test func aModelAtTheEdgeOfDoubleShowsNoAxes() {
        let huge = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(repeating: 1e300), max: SIMD3(repeating: 1e300 + 1e290)))
        var camera = OrbitCamera.home
        camera.zoom = 1
        #expect(AxesLayout(placement: ModelPlacement(huge), camera: camera, viewHeight: Self.viewHeight) == nil)
        #expect(AxesInputs(mesh: huge, camera: .home, viewHeight: Self.viewHeight, style: .standard).content.segments.isEmpty)
    }

    /// Far, but not too far to measure: the axes miss the view, and the
    /// line counts stay countable.
    @Test func aModelFarOutButMeasurableDoesNotCrash() throws {
        let far = MeshV1(triangles: PreviewMeshes.box(min: SIMD3(repeating: 1e15), max: SIMD3(repeating: 1e15 + 1)))
        #expect(try layout(far).segments(.standard).isEmpty)
    }

    // MARK: Counting lines

    @Test func indicesCoverTheRangeInclusive() {
        #expect(AxesLayout.indices(from: -2.5, to: 3, spacing: 1) == -2 ... 3)
    }

    @Test func noMultipleInTheRangeIsNone() {
        #expect(AxesLayout.indices(from: 0.2, to: 0.8, spacing: 1) == nil)
    }

    @Test func overTheLimitIsNone() {
        #expect(AxesLayout.indices(from: 0, to: Double(AxesLayout.maximumLines), spacing: 1) == nil)
        #expect(AxesLayout.indices(from: 0, to: Double(AxesLayout.maximumLines - 1), spacing: 1) != nil)
    }

    @Test(arguments: [1e300, .infinity, .nan])
    func uncountableIsNone(_ bound: Double) {
        #expect(AxesLayout.indices(from: 0, to: bound, spacing: 1) == nil)
    }
}
