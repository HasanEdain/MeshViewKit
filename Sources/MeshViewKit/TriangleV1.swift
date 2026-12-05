import simd

/// One facet of a mesh, its vertices in counter-clockwise order seen from
/// outside the solid.
public nonisolated struct TriangleV1: Equatable, Sendable {

    public var a: SIMD3<Double>
    public var b: SIMD3<Double>
    public var c: SIMD3<Double>

    public init(_ a: SIMD3<Double>, _ b: SIMD3<Double>, _ c: SIMD3<Double>) {
        self.a = a
        self.b = b
        self.c = c
    }

    /// The unit normal from the winding, or `.zero` for a triangle with no
    /// area. An STL file's own normals aren't trusted; this is recomputed.
    public var normal: SIMD3<Double> {
        let vector = cross(b - a, c - a)
        let magnitude = length(vector)
        return magnitude > 0 ? vector / magnitude : .zero
    }
}
