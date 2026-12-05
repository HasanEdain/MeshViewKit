/// A new mesh reaching the screen, as `MeshViewV1` reports it to its host:
/// how many triangles, how long building the model took, and how long from
/// starting to build it until the first frame with it in (the first scene
/// update after it was added, which draws it).
public nonisolated struct MeshShownV1: Equatable, Sendable {

    public let triangleCount: Int
    /// Turning the mesh into RealityKit's model, on the main thread.
    public let build: Duration
    /// From starting the build to the first frame that draws the model; on
    /// the view's first mesh this includes RealityKit starting up.
    public let firstFrame: Duration

    public init(triangleCount: Int, build: Duration, firstFrame: Duration) {
        self.triangleCount = triangleCount
        self.build = build
        self.firstFrame = firstFrame
    }
}
