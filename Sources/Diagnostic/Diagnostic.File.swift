public import Source
internal import Standard_Library_Extensions
public import Text

extension Diagnostic {
    public struct File: Sendable {

        public let content: String

        public let filename: String?

        let lines: [Range<String.Index>]

        public init(content: String, filename: String? = nil) {
            self.content = content
            self.filename = filename

            let utf8 = content.utf8
            var lines: [Range<String.Index>] = []
            lines.reserveCapacity(utf8.count(where: { $0 == 0x0A }) &+ 1)
            var start = utf8.startIndex
            var end = start
            while end < utf8.endIndex {
                if utf8[end] == 0x0A {
                    let last = end > start ? utf8.index(before: end) : end
                    lines.append(start..<(utf8[last] == 0x0D ? last : end))
                    start = utf8.index(after: end)
                }
                end = utf8.index(after: end)
            }
            if start < end || lines.isEmpty { lines.append(start..<end) }
            self.lines = lines
        }
    }
}

extension Diagnostic.File {

    public func location(at offset: Text.Position) -> Source.Location {
        let utf8 = content.utf8
        let end = Text.Position(_unchecked: Ordinal(UInt(bitPattern: utf8.count)))
        let target = utf8.index(utf8.startIndex, offsetBy: Int(bitPattern: min(offset, end)))
        let line = lines.index(partitioning: { $0.lowerBound > target })
        let column = utf8.distance(from: lines[line &- 1].lowerBound, to: target) &+ 1

        return Source.Location(
            fileID: filename ?? "",
            line: Text.Line.Number(UInt(bitPattern: line)),
            column: Text.Line.Column(_unchecked: Cardinal(UInt(bitPattern: column)))
        )
    }

    public func line(_ number: Text.Line.Number) -> String? {
        guard number >= 1, number <= last else { return nil }
        return String(content(of: number))
    }

    var last: Text.Line.Number {
        Text.Line.Number(UInt(bitPattern: lines.count))
    }

    func content(of number: Text.Line.Number) -> Substring {
        content[lines[Int(bitPattern: number.underlying &- 1)]]
    }

    func lines(around number: Text.Line.Number, context: UInt) -> StrideThrough<UInt> {
        let line = number.underlying
        let count = last.underlying
        return stride(from: line > context ? line &- context : 1, through: min(count, line &+ min(context, count)), by: 1)
    }

    func capacity(of lines: StrideThrough<UInt>) -> Int {
        lines.reduce(into: 0) { total, line in
            total &+= content(of: Text.Line.Number(line)).utf8.count &+ 16
        }
    }
}

extension Diagnostic.File: Swift.Equatable {}
extension Diagnostic.File: Swift.Hashable {}
