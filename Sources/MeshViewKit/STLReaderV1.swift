import Foundation

/// Reads an STL, ASCII or binary, into a `MeshV1`. Each read is logged as an
/// event (`reading.read` or `reading.failed`; see the README).
public nonisolated enum STLReaderV1 {

    /// Reads the STL at `url`.
    public static func mesh(contentsOf url: URL) throws(STLReadErrorV1) -> MeshV1 {
        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            MeshViewKitLog.reading.error("an STL couldn't be read: \(error.localizedDescription, privacy: .public)")
            log(failure: .unreadableFile)
            throw .unreadableFile
        }
        return try mesh(from: data)
    }

    /// Reads STL `data`, telling the format by its length (`STLFormat`).
    public static func mesh(from data: Data) throws(STLReadErrorV1) -> MeshV1 {
        do throws(STLReadErrorV1) {
            guard !data.isEmpty else { throw .empty }
            let format = STLFormat.detect(data: data)
            let mesh = switch format {
            case .ascii: try ASCIISTLParser.parse(data)
            case .binary: try BinarySTLParser.parse(data)
            }
            let json = #"{"event": "reading.read", "v": 1, "format": "\#(format)", "triangles": \#(mesh.triangleCount)}"#
            MeshViewKitLog.reading.notice("\(json, privacy: .public)")
            return mesh
        } catch {
            log(failure: error)
            throw error
        }
    }

    private static func log(failure: STLReadErrorV1) {
        let json = #"{"event": "reading.failed", "v": 1, "reason": "\#(failure.code)"}"#
        MeshViewKitLog.reading.error("\(json, privacy: .public)")
    }
}
