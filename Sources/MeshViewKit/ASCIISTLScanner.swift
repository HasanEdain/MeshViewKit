/// The `vertex` lines of ASCII STL, found in its UTF-8 bytes. Lines break
/// where Swift's `Character.isNewline` would (`\r\n` is one), so line
/// numbers are as an editor shows them. A line holding any non-ASCII byte
/// is split as text, so its fields are exactly as `Character`s split them;
/// every other line is split on spaces and tabs, the only whitespace an
/// ASCII line can hold between its breaks. Numbers are read by `Double`'s
/// own parser either way.
nonisolated enum ASCIISTLScanner {

    /// A `vertex` line: its point, or that it isn't three finite numbers.
    enum Reading: Equatable {
        case point(SIMD3<Double>)
        case malformed
    }

    /// A `vertex` line and its number, counting from 1.
    struct Vertex: Equatable {
        let line: Int
        let reading: Reading
    }

    private static let solid = Array(ASCIISTLParser.solidKeyword.utf8)
    private static let vertex = Array(ASCIISTLParser.vertexKeyword.utf8)
    private static let space: UInt8 = 0x20, tab: UInt8 = 0x09
    private static let lineFeed: UInt8 = 0x0A, verticalTab: UInt8 = 0x0B, formFeed: UInt8 = 0x0C, carriageReturn: UInt8 = 0x0D
    /// A `vertex` line's fields: the word and three numbers.
    private static let vertexFields = 4

    /// Every `vertex` line in order; `nil` unless, after any leading ASCII
    /// whitespace, the text begins with `solid`.
    static func vertices(in bytes: UnsafeBufferPointer<UInt8>) -> [Vertex]? {
        var index = 0
        while index < bytes.count, bytes[index] == space || (tab ... carriageReturn).contains(bytes[index]) { index += 1 }
        guard index + solid.count <= bytes.count, bytes[index ..< index + solid.count].elementsEqual(solid) else { return nil }
        var found: [Vertex] = []
        var line = 1, start = 0
        while true {
            let (end, next) = lineEnd(in: bytes, from: start)
            if let reading = reading(UnsafeBufferPointer(rebasing: bytes[start ..< end])) {
                found.append(Vertex(line: line, reading: reading))
            }
            guard let next else { return found }
            start = next
            line += 1
        }
    }

    /// Where the line from `start` ends, and where the next begins (`nil`
    /// once the text ends).
    private static func lineEnd(in bytes: UnsafeBufferPointer<UInt8>, from start: Int) -> (end: Int, next: Int?) {
        var index = start
        while index < bytes.count {
            switch bytes[index] {
            case lineFeed, verticalTab, formFeed:
                return (index, index + 1)
            case carriageReturn:
                let crlf = index + 1 < bytes.count && bytes[index + 1] == lineFeed
                return (index, index + (crlf ? 2 : 1))
            case 0xC2 where index + 1 < bytes.count && bytes[index + 1] == 0x85:              // U+0085, next line
                return (index, index + 2)
            case 0xE2 where index + 2 < bytes.count && bytes[index + 1] == 0x80
                && (bytes[index + 2] == 0xA8 || bytes[index + 2] == 0xA9):                   // U+2028, U+2029
                return (index, index + 3)
            default:
                index += 1
            }
        }
        return (bytes.count, nil)
    }

    /// What a line says, if it is a `vertex` line.
    private static func reading(_ line: UnsafeBufferPointer<UInt8>) -> Reading? {
        // The first field: anything but `vertex` is skipped without a further look.
        var index = 0
        while index < line.count, line[index] == space || line[index] == tab { index += 1 }
        let wordStart = index
        while index < line.count, line[index] != space, line[index] != tab {
            guard line[index] < 0x80 else { return readingAsText(line) }
            index += 1
        }
        guard line[wordStart ..< index].elementsEqual(vertex) else { return nil }
        // Three numbers, then nothing: read in place, with no arrays.
        var numbers = SIMD3<Double>()
        for axis in 0 ..< 3 {
            while index < line.count, line[index] == space || line[index] == tab { index += 1 }
            let start = index
            while index < line.count, line[index] != space, line[index] != tab {
                guard line[index] < 0x80 else { return readingAsText(line) }
                index += 1
            }
            guard index > start, let number = Double(String(decoding: line[start ..< index], as: UTF8.self)),
                  number.isFinite else { return Self.rest(of: line, from: index).isASCII ? .malformed : readingAsText(line) }
            numbers[axis] = number
        }
        let rest = Self.rest(of: line, from: index)
        guard rest.isASCII else { return readingAsText(line) }
        return rest.isBlank ? .point(numbers) : .malformed
    }

    /// Whether what follows `index` is ASCII, and whether it is only spaces and tabs.
    private static func rest(of line: UnsafeBufferPointer<UInt8>, from index: Int) -> (isASCII: Bool, isBlank: Bool) {
        var isBlank = true
        for byte in line[index...] {
            if byte >= 0x80 { return (false, false) }
            if byte != space, byte != tab { isBlank = false }
        }
        return (true, isBlank)
    }

    /// A line with non-ASCII bytes, split as `Character`s are.
    private static func readingAsText(_ line: UnsafeBufferPointer<UInt8>) -> Reading? {
        let fields = String(decoding: line, as: UTF8.self).split(whereSeparator: \.isWhitespace)
        guard fields.first == Substring(ASCIISTLParser.vertexKeyword) else { return nil }
        let numbers = fields.dropFirst().compactMap { Double($0) }
        guard fields.count == vertexFields, numbers.count == 3, numbers.allSatisfy(\.isFinite) else { return .malformed }
        return .point(SIMD3(numbers[0], numbers[1], numbers[2]))
    }
}
