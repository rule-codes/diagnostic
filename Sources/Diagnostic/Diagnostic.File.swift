public import Source
public import Text

extension Diagnostic {
    public struct File: Sendable {

        public let content: String

        // swift-linter:disable:next raw concept
        // REASON: the label a diagnostic prints for its source and passes on as a fileID, never opened; looked at Path and Path.Component, which name a place on disk and refuse a label such as an empty name, and diagnostic depends on neither.
        public let filename: String?

        @usableFromInline
        let lineStarts: [String.Index]

        // swift-linter:disable:next raw concept
        // REASON: the label a diagnostic prints for its source and passes on as a fileID, never opened; looked at Path and Path.Component, which name a place on disk and refuse a label such as an empty name, and diagnostic depends on neither.
        public init(content: String, filename: String? = nil) {
            self.content = content
            self.filename = filename

            var starts: [String.Index] = [content.startIndex]
            let utf8 = content.utf8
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

        return Source.Location.init(fileID: filename ?? "", line: Text.Line.Number(UInt(lineNumber)), column: Text.Line.Column(_unchecked: Cardinal(UInt(column))))
    }

    public func line(_ number: Text.Line.Number) -> String? {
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
            return ""
        }

        return String(content[start..<end])
    }

    @_disfavoredOverload
    @available(*, deprecated, message: "rewrite: line(Text.Line.Number(exactly: $0) ?? 0)")
    public func line(_ lineNumber: Int) -> String? {
        line(Text.Line.Number(exactly: lineNumber) ?? 0)
    }
}
