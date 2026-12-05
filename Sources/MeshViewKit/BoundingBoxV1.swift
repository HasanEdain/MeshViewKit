import simd

/// An axis-aligned box. `empty` has inverted, infinite bounds, so a union
/// with it gives exactly the other point or box.
public nonisolated struct BoundingBoxV1: Equatable, Sendable {

    public var min: SIMD3<Double>
    public var max: SIMD3<Double>

    public init(min: SIMD3<Double>, max: SIMD3<Double>) {
        self.min = min
        self.max = max
    }

    public static let empty = BoundingBoxV1(min: SIMD3(repeating: .infinity), max: SIMD3(repeating: -.infinity))

    /// Whether the box holds no point.
    public var isEmpty: Bool {
        any(min .> max)
    }

    /// The extent along each axis, `.zero` when empty.
    public var size: SIMD3<Double> {
        isEmpty ? .zero : max - min
    }

    /// The middle, `.zero` when empty.
    public var center: SIMD3<Double> {
        isEmpty ? .zero : (min + max) / 2
    }

    /// The smallest box holding this one and `point`.
    public func union(with point: SIMD3<Double>) -> BoundingBoxV1 {
        BoundingBoxV1(min: simd.min(min, point), max: simd.max(max, point))
    }
}
