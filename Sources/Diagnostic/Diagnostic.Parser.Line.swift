internal import Path
internal import Source

extension Diagnostic.Parser {

    internal enum Line {
    }
}

extension Diagnostic.Parser.Line {

    internal static func parse(_ line: Swift::Substring.UTF8View) -> Diagnostic.Record? {
        guard let (_, position) = split(afterDrive(line)),
            let (lineText, afterLine) = split(position),
            let (columnText, afterColumn) = split(afterLine),
            let (keyword, text) = split(afterColumn),
            let lineNumber = number(lineText),
            let columnNumber = number(columnText),
            let severity = severity(forKeyword: Swift::Substring(keyword).trimmingPrefixWhitespace())
        else { return nil }
        let path = Swift::String(Swift::Substring(line.dropLast(position.count).dropLast()))
        let message = Swift::String(Swift::Substring(text.last == 0x0D ? text.dropLast() : text).trimmingPrefixWhitespace())
        return Diagnostic.Record(
            location: Source.Location(fileID: path, filePath: filePath(path), line: Text.Line.Number(lineNumber), column: Text.Line.Column(_unchecked: Cardinal(columnNumber))),
            severity: severity,
            identifier: "swift_build_diagnostic",
            message: message
        )
    }

    private static func split(_ text: Swift::Substring.UTF8View) -> (head: Swift::Substring.UTF8View, tail: Swift::Substring.UTF8View)? {
        let head = text.prefix { $0 != 0x3A }
        guard head.endIndex < text.endIndex else { return nil }
        return (head, text[text.index(after: head.endIndex)...])
    }

    private static func number(_ text: Swift::Substring.UTF8View) -> Swift::UInt? {
        Swift::Int(Swift::Substring(text)).flatMap { Swift::UInt(exactly: $0) }
    }

    private static func filePath(_ text: Swift::String) -> Path? {
        do throws(Path.Error) {
            return try Path(validating: text)
        } catch {
            return nil
        }
    }

    private static func afterDrive(_ line: Swift::Substring.UTF8View) -> Swift::Substring.UTF8View {
        var bytes = line.makeIterator()
        guard let letter = bytes.next(), bytes.next() == 0x3A, let separator = bytes.next(),
            (0x41...0x5A).contains(letter) || (0x61...0x7A).contains(letter),
            separator == 0x5C || separator == 0x2F
        else { return line }
        return line.dropFirst(2)
    }

    internal static func severity(forKeyword keyword: Swift::Substring) -> Diagnostic.Severity? {
        switch keyword {
        case "error": return .error
        case "warning": return .warning
        case "note": return .note
        case "remark": return .remark
        default: return nil
        }
    }
}

extension Swift::Substring {
    fileprivate func trimmingPrefixWhitespace() -> Swift::Substring {
        self.drop(while: { $0 == " " || $0 == "\t" })
    }
}
