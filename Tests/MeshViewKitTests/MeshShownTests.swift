import AppKit
import Testing
@testable import MeshViewKit

/// A new mesh is reported once, on the first frame after it is built.
@MainActor
@Suite("Mesh shown")
struct MeshShownTests {

    private final class Reports {
        var shown: [MeshShownV1] = []
    }

    private func scene() -> (MeshScene, Reports) {
        let scene = MeshScene(), reports = Reports()
        scene.onShown = { reports.shown.append($0) }
        return (scene, reports)
    }

    @Test func aNewMeshIsReportedOnItsFirstFrame() throws {
        let (scene, reports) = scene()
        scene.show(PreviewMeshes.boxAndWedge, color: .systemTeal)
        #expect(reports.shown.isEmpty)
        scene.frameUpdated()
        let shown = try #require(reports.shown.first)
        #expect(shown.triangleCount == PreviewMeshes.boxAndWedge.triangleCount)
        #expect(shown.build >= .zero && shown.firstFrame >= shown.build)
    }

    @Test func laterFramesDontReportItAgain() {
        let (scene, reports) = scene()
        scene.show(PreviewMeshes.boxAndWedge, color: .systemTeal)
        scene.frameUpdated()
        scene.frameUpdated()
        #expect(reports.shown.count == 1)
    }

    @Test func framesWithNoNewMeshReportNothing() {
        let (scene, reports) = scene()
        scene.frameUpdated()
        #expect(reports.shown.isEmpty)
    }

    @Test func anEmptyMeshIsNeverReported() {
        let (scene, reports) = scene()
        scene.show(MeshV1(), color: .systemTeal)
        scene.frameUpdated()
        #expect(reports.shown.isEmpty)
    }

    /// A mesh replaced before it was drawn is never reported; its successor is.
    @Test func onlyTheMeshThatIsDrawnIsReported() throws {
        let (scene, reports) = scene()
        scene.show(PreviewMeshes.boxAndWedge, color: .systemTeal)
        scene.show(PreviewMeshes.plate, color: .systemTeal)
        scene.frameUpdated()
        #expect(reports.shown.count == 1)
        #expect(try #require(reports.shown.first).triangleCount == PreviewMeshes.plate.triangleCount)
    }

    @Test(arguments: [(Duration.zero, 0), (.milliseconds(1_464), 1_464), (.microseconds(999), 0), (.seconds(3), 3_000)])
    func durationsLogInWholeMilliseconds(_ duration: Duration, _ expected: Int) {
        #expect(duration.milliseconds == expected)
    }
}
