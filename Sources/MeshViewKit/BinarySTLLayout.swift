/// The fixed layout of a binary STL: a header, a triangle count, then each
/// triangle's normal and three vertices as little-endian floats and a
/// two-byte attribute field.
nonisolated enum BinarySTLLayout {
    static let headerSize = 80
    static let triangleCountSize = 4
    static let prefixSize = headerSize + triangleCountSize
    static let floatSize = MemoryLayout<Float>.size
    /// The normal and three vertices, three floats each, then the attribute bytes.
    static let bytesPerTriangle = 12 * floatSize + 2

    /// The length a binary STL with `triangleCount` triangles has.
    static func length(triangleCount: UInt32) -> Int {
        prefixSize + bytesPerTriangle * Int(triangleCount)
    }
}
