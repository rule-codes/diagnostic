public import Source
public import Text

extension Diagnostic {
    public struct File: Sendable {

        public let content: String

        public let filename: String?

        @usableFromInline
        let lineStarts: [String.Index]

        public init(content: String, filename: String? = nil) {
            self.content = content
            self.filename = filename

            let utf8 = content.utf8
            var starts: [String.Index] = []
            starts.reserveCapacity(utf8.count(where: { $0 == 0x0A }) + 1)
            starts.append(content.startIndex)
            var pos = utf8.startIndex
            while pos < utf8.endIndex {
                if utf8[pos] == 0x0A {
                    let next = utf8.index(after: pos)
                    if next < utf8.endIndex {
                        starts.append(next)
                    }
                }
                pos = utf8.index(after: pos)
            }
            self.lineStarts = starts
        }
    }
}

extension Diagnostic.File {

    public func location(at offset: Text.Position) -> Source.Location {
        let rawOffset = Int(bitPattern: offset)
        let targetIndex = content.utf8.index(
            content.utf8.startIndex,
            offsetBy: min(rawOffset, content.utf8.count)
        )

        var lo = 0
        var hi = lineStarts.index(before: lineStarts.endIndex)

        while lo < hi {
            let mid = (lo + hi + 1) / 2
            if lineStarts[mid] <= targetIndex {
                lo = mid
            } else {
                hi = mid - 1
            }
        }

        let lineNumber = lo + 1
        let lineStart = lineStarts[lo]

        let column = content.utf8.distance(from: lineStart, to: targetIndex) + 1

        return Source.Location(fileID: filename ?? "", line: Text.Line.Number(UInt(lineNumber)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))
    }

    public func line(_ number: Text.Line.Number) -> String? {
        content(of: number).map { String($0) }
    }

    func content(of number: Text.Line.Number) -> Substring? {
        guard number.underlying >= 1 && number.underlying <= UInt(lineStarts.count) else {
            return nil
        }

        let idx = Int(number.underlying - 1)
        let start = lineStarts[idx]
        let end: String.Index

        end =
            if idx + 1 < lineStarts.count {

                content.index(before: lineStarts[idx + 1])
            } else if content.utf8.last == 0x0A {
                content.index(before: content.endIndex)
            } else {
                content.endIndex
            }

        if start >= end {
            return content[start..<start]
        }

        return content[start..<end]
    }

    func capacity(of lines: ClosedRange<Int>) -> Int {
        lines.reduce(into: 0) { total, line in
            total += (content(of: Text.Line.Number(UInt(line)))?.utf8.count ?? 0) + 16
        }
    }
}

extension Diagnostic.File: Swift.Equatable {}
extension Diagnostic.File: Swift.Hashable {}
