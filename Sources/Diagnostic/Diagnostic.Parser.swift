extension Diagnostic {

    public enum Parser: Swift::Sendable {
    }
}

extension Diagnostic.Parser {

    public static func parse(stderr text: Swift::String) -> [Diagnostic.Record] {

        var records: [Diagnostic.Record] = []
        let utf8 = text.utf8
        var start = utf8.startIndex
        while start < utf8.endIndex {
            let line = utf8[start...].prefix { $0 != 0x0A }
            if let record = Line.parse(line) { records.append(record) }
            start = line.endIndex < utf8.endIndex ? utf8.index(after: line.endIndex) : line.endIndex
        }
        return records
    }
}
