import Foundation

extension Data {

    /// The little-endian `UInt32` `offset` bytes from the start, or `nil`
    /// past the end.
    nonisolated func readUInt32LE(at offset: Int) -> UInt32? {
        guard offset >= 0, offset + MemoryLayout<UInt32>.size <= count else { return nil }
        let base = startIndex + offset
        return UInt32(self[base]) | UInt32(self[base + 1]) << 8 | UInt32(self[base + 2]) << 16 | UInt32(self[base + 3]) << 24
    }

    /// The little-endian IEEE 754 `Float` `offset` bytes from the start, or
    /// `nil` past the end.
    nonisolated func readFloatLE(at offset: Int) -> Float? {
        readUInt32LE(at: offset).map(Float.init(bitPattern:))
    }
}
