import CoreGraphics
import Foundation
import simd
import Testing
@testable import MeshViewKit

@Suite("Projection")
struct ProjectionTests {

    private static let size = CGSize(width: 400, height: 300)
    private static let tolerance = 1e-9
    private static let halfAngle = OrbitCamera.fieldOfViewDegrees * .pi / 180 / 2

    private func near(_ a: CGPoint?, _ b: CGPoint) -> Bool {
        guard let a else { return false }
        return abs(a.x - b.x) < Self.tolerance && abs(a.y - b.y) < Self.tolerance
    }

    private var center: CGPoint { CGPoint(x: Self.size.width / 2, y: Self.size.height / 2) }

    // MARK: Where points land

    @Test(arguments: [OrbitCamera.home, .alongX, .alongY, .alongZ, OrbitCamera(yaw: 2, pitch: -1, zoom: 7)])
    func theTargetIsTheViewsCenter(_ camera: OrbitCamera) {
        #expect(near(camera.project(.zero, viewSize: Self.size), center))
    }

    @Test func lookingDownXIsRightAndYIsUp() throws {
        let right = try #require(OrbitCamera.alongZ.project(SIMD3(0.5, 0, 0), viewSize: Self.size))
        let up = try #require(OrbitCamera.alongZ.project(SIMD3(0, 0.5, 0), viewSize: Self.size))
        #expect(right.x > center.x && abs(right.y - center.y) < Self.tolerance)
        #expect(up.y < center.y && abs(up.x - center.x) < Self.tolerance)
    }

    @Test func fromTheFrontZIsUp() throws {
        let top = try #require(OrbitCamera.alongY.project(SIMD3(0, 0, 0.5), viewSize: Self.size))
        #expect(top.y < center.y)
    }

    /// A point at the field of view's edge, in the target's plane, lands on
    /// the view's top edge.
    @Test func theVerticalFieldOfViewSpansTheViewsHeight() {
        let camera = OrbitCamera.alongY
        let edge = SIMD3(0, 0, tan(Self.halfAngle) * camera.distance)
        #expect(near(camera.project(edge, viewSize: Self.size), CGPoint(x: center.x, y: 0)))
    }

    /// Screen points are square: the same distance across reaches as far
    /// as it does up, whatever the view's width.
    @Test func horizontalScaleMatchesVertical() {
        let camera = OrbitCamera.alongY
        let across = SIMD3(tan(Self.halfAngle) * camera.distance, 0, 0)
        #expect(near(camera.project(across, viewSize: Self.size), CGPoint(x: center.x + Self.size.height / 2, y: center.y)))
    }

    @Test func pointsPerViewUnitIsWhatAUnitAtTheTargetSpans() throws {
        let camera = OrbitCamera.home
        let unit = try #require(camera.project(camera.right, viewSize: Self.size))
        #expect(abs(unit.x - center.x - camera.pointsPerViewUnit(viewHeight: Self.size.height)) < Self.tolerance)
    }

    @Test func zoomingInMagnifies() {
        let height = Self.size.height
        #expect(OrbitCamera.home.zoomed(by: 2).pointsPerViewUnit(viewHeight: height)
                > OrbitCamera.home.pointsPerViewUnit(viewHeight: height))
    }

    @Test func nearerPointsSpreadFurther() throws {
        let camera = OrbitCamera.alongY
        let nearPoint = try #require(camera.project(SIMD3(0.5, -1, 0), viewSize: Self.size))
        let farPoint = try #require(camera.project(SIMD3(0.5, 1, 0), viewSize: Self.size))
        #expect(nearPoint.x > farPoint.x)
    }

    // MARK: Back from the screen

    @Test(arguments: [OrbitCamera.home, .alongX, .alongZ, OrbitCamera(yaw: 2, pitch: -1, zoom: 7)])
    func unprojectingAProjectedPointGivesItBack(_ camera: OrbitCamera) throws {
        let point = SIMD3(0.3, -0.2, 0.4)
        let screen = try #require(camera.project(point, viewSize: Self.size))
        let back = camera.unproject(screen, depth: camera.depth(of: point), viewSize: Self.size)
        #expect(length(back - point) < Self.tolerance)
    }

    @Test func theCentreUnprojectsOntoTheLineOfSight() {
        let camera = OrbitCamera.home
        let point = camera.unproject(center, depth: 2, viewSize: Self.size)
        #expect(length(point - (camera.position - camera.direction * 2)) < Self.tolerance)
    }

    @Test func theTargetIsAtTheCamerasDistance() {
        #expect(abs(OrbitCamera.home.depth(of: .zero) - OrbitCamera.home.distance) < Self.tolerance)
    }

    @Test func anEmptyViewUnprojectsOntoTheLineOfSight() {
        let camera = OrbitCamera.home
        #expect(length(camera.unproject(CGPoint(x: 5, y: 5), depth: 1, viewSize: .zero) - (camera.position - camera.direction)) < Self.tolerance)
    }

    // MARK: What isn't drawn

    @Test func aPointBehindTheCameraIsNotProjected() {
        let camera = OrbitCamera.home
        #expect(camera.project(camera.position + camera.direction, viewSize: Self.size) == nil)
    }

    @Test func theCamerasOwnPositionIsNotProjected() {
        #expect(OrbitCamera.home.project(OrbitCamera.home.position, viewSize: Self.size) == nil)
    }

    @Test func theNearClipIsTheLimit() {
        let camera = OrbitCamera.home
        let inFront = camera.position - camera.direction * OrbitCamera.nearClip * 2
        let tooNear = camera.position - camera.direction * OrbitCamera.nearClip / 2
        #expect(camera.project(inFront, viewSize: Self.size) != nil)
        #expect(camera.project(tooNear, viewSize: Self.size) == nil)
    }

    @Test func anEmptyViewPutsEverythingAtItsCorner() {
        #expect(near(OrbitCamera.home.project(SIMD3(0.3, 0.2, 0.1), viewSize: .zero), .zero))
    }
}
