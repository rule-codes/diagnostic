internal import Path
internal import Source

extension Diagnostic.Parser {

    internal enum Line {
    }
}

extension Diagnostic.Parser.Line {

    internal static func parse(_ line: Swift::Substring) -> Diagnostic.Record? {
        let drive = driveLength(of: line)
        var cursor = line.utf8.index(line.startIndex, offsetBy: drive)
        var found = 0
        var positions = (line.endIndex, line.endIndex, line.endIndex, line.endIndex)
        while found < 4, let colon = line.utf8[cursor...].firstIndex(of: 0x3A) {
            switch found {
            case 0: positions.0 = colon
            case 1: positions.1 = colon
            case 2: positions.2 = colon
            default: positions.3 = colon
            }
            found += 1
            cursor = line.utf8.index(after: colon)
        }
        guard found == 4 else { return nil }
        guard let lineNumber = Swift::Int(line[line.index(after: positions.0)..<positions.1]),
            let columnNumber = Swift::Int(line[line.index(after: positions.1)..<positions.2])
        else { return nil }
        guard let severity = severity(forKeyword: line[line.index(after: positions.2)..<positions.3].trimmingPrefixWhitespace())
        else { return nil }
        let path = Swift::String(line[line.startIndex..<positions.0])
        let message = Swift::String(line[line.index(after: positions.3)...].trimmingPrefixWhitespace())
        return Diagnostic.Record(
            location: Source.Location(fileID: path, filePath: filePath(path), line: Text.Line.Number(UInt(lineNumber)), column: Text.Line.Column(_unchecked: Cardinal(UInt(columnNumber)))),
            severity: severity,
            identifier: "swift_build_diagnostic",
            message: message
        )
    }

    private static func filePath(_ text: Swift::String) -> Path? {
        do throws(Path.Error) {
            return try Path(validating: text)
        } catch {
            return nil
        }
    }

    internal static func driveLength(of line: Swift::Substring) -> Int {
        var bytes = line.utf8.makeIterator()
        guard let letter = bytes.next(), let colon = bytes.next(), let separator = bytes.next() else { return 0 }
        return ((0x41...0x5A).contains(letter) || (0x61...0x7A).contains(letter))
            && colon == 0x3A
            && (separator == 0x5C || separator == 0x2F)
            ? 2 : 0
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
