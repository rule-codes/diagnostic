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
            let newline = utf8[start...].firstIndex(of: 0x0A) ?? utf8.endIndex
            var end = newline
            if end > start, utf8[utf8.index(before: end)] == 0x0D {
                end = utf8.index(before: end)
            }
            if start < newline, let record = Line.parse(text[start..<end]) {
                records.append(record)
            }
            start = newline < utf8.endIndex ? utf8.index(after: newline) : newline
        }
        return records
    }
}
