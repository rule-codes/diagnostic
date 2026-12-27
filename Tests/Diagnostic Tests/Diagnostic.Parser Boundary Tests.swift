import Source
import Testing
import Text

@testable import Diagnostic

extension `Diagnostic.Parser Tests`.Test.`Edge Case` {
    @Test
    func `empty input and blank lines give no records`() {
        #expect(Diagnostic.Parser.parse(stderr: "").isEmpty)
        #expect(Diagnostic.Parser.parse(stderr: "\n\r\n\n").isEmpty)
    }

    @Test
    func `colons inside the message are kept`() {
        let records = Diagnostic.Parser.parse(stderr: "/a.swift:1:2: error: expected ':' in 'a: b'")
        #expect(records.count == 1)
        #expect(records.first?.message == "expected ':' in 'a: b'")
    }

    @Test
    func `unknown severities and non-numeric positions are skipped`() {
        #expect(Diagnostic.Parser.parse(stderr: "/a.swift:1:2: fatal: nope").isEmpty)
        #expect(Diagnostic.Parser.parse(stderr: "/a.swift:x:2: error: nope").isEmpty)
        #expect(Diagnostic.Parser.parse(stderr: "Compiling module A").isEmpty)
    }

    @Test
    func `CRLF line endings are accepted`() {
        let records = Diagnostic.Parser.parse(stderr: "/a.swift:1:2: warning: w\r\n/b.swift:3:4: note: n\r\n")
        #expect(records.map(\.severity) == [.warning, .note])
        #expect(records.map(\.message) == ["w", "n"])
    }

    @Test
    func `a Windows drive-letter path keeps its line and column`() {
        let records = Diagnostic.Parser.parse(stderr: #"C:\src\a.swift:3:4: error: bad"#)
        #expect(records.count == 1)
        #expect(records.first?.location.file.path == #"C:\src\a.swift"#)
        #expect(records.first?.location.line.underlying == 3)
        #expect(records.first?.location.column.underlying == 4)
        #expect(records.first?.message == "bad")
    }

    @Test
    func `a drive-letter path with forward slashes keeps its line and column`() {
        let records = Diagnostic.Parser.parse(stderr: "C:/src/a.swift:3:4: error: bad")
        #expect(records.map(\.location.file.path) == ["C:/src/a.swift"])
        #expect(records.map(\.location.line.underlying) == [3])
        #expect(records.map(\.location.column.underlying) == [4])
    }

    @Test(arguments: ["/a.swift:-1:2: error: nope", "/a.swift:1:-2: error: nope", "/a.swift:1:2", "/a.swift:1:2: error"])
    func `a line without a position and a message is skipped`(_ line: String) {
        #expect(Diagnostic.Parser.parse(stderr: line + "\n/b.swift:3:4: note: n").map(\.message) == ["n"])
    }

    @Test
    func `a file name that is no path keeps its text and has no path`() {
        let records = Diagnostic.Parser.parse(stderr: "a\u{0}b.swift:1:2: error: bad")
        #expect(records.map(\.location.file.id) == ["a\u{0}b.swift"])
        #expect(records.map(\.location.file.path) == [nil])
    }

    @Test(arguments: ["c:/a.swift", #"z:\a.swift"#, "Z:/a.swift", "c", "1"])
    func `a letter, a colon and a slash open a drive, and any other colon ends the file name`(_ file: String) {
        #expect(Diagnostic.Parser.parse(stderr: file + ":3:4: error: bad").map(\.location.file.id) == [file])
    }

    @Test
    func `a digit before a colon and a slash is no drive`() {
        #expect(Diagnostic.Parser.parse(stderr: "1:/a.swift:3:4: error: bad").isEmpty)
    }
}
