import Foundation

/// The two encodings of an STL.
nonisolated enum STLFormat: String, Equatable {
    case ascii
    case binary

    /// Which one `data` is. A leading `solid` isn't trusted (some binary
    /// headers begin with it): data whose length is exactly what its
    /// triangle count gives is binary, anything else is read as ASCII.
    static func detect(data: Data) -> STLFormat {
        guard let count = data.readUInt32LE(at: BinarySTLLayout.headerSize) else { return .ascii }
        return data.count == BinarySTLLayout.length(triangleCount: count) ? .binary : .ascii
    }
}
