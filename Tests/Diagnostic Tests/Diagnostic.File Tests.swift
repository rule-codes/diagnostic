import Diagnostic
import Source
import Testing
import Text

enum `Diagnostic Tests` {}

extension `Diagnostic Tests` {
    @Suite
    struct `Diagnostic.File` {
    }
}

extension `Diagnostic Tests`.`Diagnostic.File` {
    @Suite struct `Line Starts` {}

    @Suite struct `Line Content` {}

    @Suite struct Location {}
}

extension `Diagnostic Tests`.`Diagnostic.File`.`Line Starts` {
    @Test
    func `Single line has one line start`() {
        let source = Diagnostic.File(content: "hello")
        #expect(source.line(1) == "hello")
        #expect(source.line(2) == nil)
    }

    @Test
    func `Two lines separated by newline`() {
        let source = Diagnostic.File(content: "line1\nline2")
        #expect(source.line(1) == "line1")
        #expect(source.line(2) == "line2")
        #expect(source.line(3) == nil)
    }

    @Test
    func `Multiple lines`() {
        let source = Diagnostic.File(content: "aaa\nbbb\nccc\nddd")
        #expect(source.line(1) == "aaa")
        #expect(source.line(2) == "bbb")
        #expect(source.line(3) == "ccc")
        #expect(source.line(4) == "ddd")
        #expect(source.line(5) == nil)
    }

    @Test
    func `Trailing newline does not create phantom line`() {
        let source = Diagnostic.File(content: "aaa\nbbb\n")
        #expect(source.line(1) == "aaa")

        #expect(source.line(2) == "bbb")
        #expect(source.line(3) == nil)
    }

    @Test
    func `Trailing CRLF is stripped from the last line`() {
        let source = Diagnostic.File(content: "aaa\r\nbbb\r\n")
        #expect(source.line(2) == "bbb")
        #expect(source.line(3) == nil)
    }

    @Test
    func `Empty content has one line`() {
        let source = Diagnostic.File(content: "")
        #expect(source.line(1)?.isEmpty == true)
        #expect(source.line(2) == nil)
    }

    @Test
    func `Consecutive newlines create empty lines`() {
        let source = Diagnostic.File(content: "a\n\nb")
        #expect(source.line(1) == "a")
        #expect(source.line(2)?.isEmpty == true)
        #expect(source.line(3) == "b")
    }
}

extension `Diagnostic Tests`.`Diagnostic.File`.`Line Content` {
    @Test
    func `Multi-byte UTF-8 on a line`() {
        let source = Diagnostic.File(content: "café\nnaïve")
        #expect(source.line(1) == "café")
        #expect(source.line(2) == "naïve")
    }

    @Test
    func `Emoji on a line`() {
        let source = Diagnostic.File(content: "hello 🌍\nworld 🚀")
        #expect(source.line(1) == "hello 🌍")
        #expect(source.line(2) == "world 🚀")
    }

    @Test
    func `Line number out of range returns nil`() {
        let source = Diagnostic.File(content: "a\nb")
        #expect(source.line(0) == nil)
        #expect(source.line(3) == nil)
    }

    @Test
    func `Large content with many lines`() {

        let lines = (0..<1000).map { "line \($0)" }
        let content = lines.joined(separator: "\n")
        let source = Diagnostic.File(content: content)

        #expect(source.line(1) == "line 0")
        #expect(source.line(500) == "line 499")
        #expect(source.line(1000) == "line 999")
        #expect(source.line(1001) == nil)
    }
}

extension `Diagnostic Tests`.`Diagnostic.File`.Location {
    @Test(
        arguments: [
            (0, 1, 1), (2, 1, 3), (3, 2, 1), (4, 3, 1), (6, 3, 3), (7, 3, 4),
        ] as [(Text.Position, Text.Line.Number, Text.Line.Column)]
    )
    func `an offset is placed on the line that holds its byte`(_ offset: Text.Position, _ line: Text.Line.Number, _ column: Text.Line.Column) {
        let source = Diagnostic.File(content: "ab\n\ncd\n", filename: "a.swift")
        #expect(source.location(at: offset) == Source.Location(fileID: "a.swift", line: line, column: column))
    }

    @Test(arguments: [8, Text.Position(_unchecked: Ordinal(UInt(Int.max) + 1)), Text.Position(_unchecked: Ordinal(.max))])
    func `an offset past the end is placed at the end`(_ offset: Text.Position) {
        let source = Diagnostic.File(content: "ab\n\ncd\n")
        #expect(source.location(at: offset) == Source.Location(fileID: "", line: 3, column: 4))
    }

    @Test
    func `a line number past every line has no text`() {
        #expect(Diagnostic.File(content: "a\nb").line(Text.Line.Number(.max)) == nil)
    }
}
