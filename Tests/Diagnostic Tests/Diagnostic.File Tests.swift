import Diagnostic
import Source
import Testing

enum `Diagnostic Tests` {}

extension `Diagnostic Tests` {
    @Suite
    struct `Diagnostic.File` {
    }
}

extension `Diagnostic Tests`.`Diagnostic.File` {
    @Suite struct `Line Starts` {}

    @Suite struct `Line Content` {}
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
        #expect(source.line(-1) == nil)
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
