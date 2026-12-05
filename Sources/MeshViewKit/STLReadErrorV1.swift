import Foundation

/// Why an STL couldn't be read. None carries a path or the file's text, so
/// each can be logged and shown as it is.
public nonisolated enum STLReadErrorV1: Error, Equatable, Sendable {
    /// The file couldn't be opened or read.
    case unreadableFile
    /// The file has no bytes.
    case empty
    /// Neither a binary STL (its length doesn't fit its triangle count) nor
    /// UTF-8 text beginning with `solid`.
    case notSTL
    /// A binary STL shorter than its declared triangles.
    case truncated
    /// An ASCII `vertex` line without three finite numbers; `line` counts from 1.
    case malformedVertex(line: Int)
    /// An ASCII STL whose vertices don't make whole triangles.
    case vertexCountNotMultipleOfThree(Int)
    /// A binary STL vertex that is infinite or not a number; `triangle` counts from 0.
    case nonFiniteVertex(triangle: Int)

    /// A short, stable name for the log.
    var code: String {
        switch self {
        case .unreadableFile: "unreadableFile"
        case .empty: "empty"
        case .notSTL: "notSTL"
        case .truncated: "truncated"
        case .malformedVertex: "malformedVertex"
        case .vertexCountNotMultipleOfThree: "vertexCountNotMultipleOfThree"
        case .nonFiniteVertex: "nonFiniteVertex"
        }
    }
}

extension STLReadErrorV1: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .unreadableFile: "The STL file couldn't be read."
        case .empty: "The STL file is empty."
        case .notSTL: "The file isn't an STL."
        case .truncated: "The STL ends before its last triangle."
        case .malformedVertex(let line): "The STL's vertex on line \(line) isn't three numbers."
        case .vertexCountNotMultipleOfThree(let count): "The STL has \(count) vertices, which don't make whole triangles."
        case .nonFiniteVertex(let triangle): "The STL's triangle \(triangle + 1) has a vertex that isn't a finite number."
        }
    }
}
