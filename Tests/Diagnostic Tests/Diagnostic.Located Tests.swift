import Diagnostic
import Source
import Testing
import Text

private enum Failure: Swift.Error, Equatable {
    case expectedEnd(remaining: Int)
    case predicateFailed(description: String)
    case literalMismatch(expected: String, found: String)
    case byteMismatch(expected: [UInt8], found: [UInt8])
    case countTooLow(expected: Int, got: Int)
}

private func position(_ offset: UInt) -> Text.Position {
    Text.Position(_unchecked: Ordinal(offset))
}

@Suite
struct `Diagnostic.Located Tests` {

    @Test
    func `the wrapper exposes its error and offset`() {
        let located = Diagnostic.Located(Failure.expectedEnd(remaining: 3), at: position(4))
        #expect(located.error == .expectedEnd(remaining: 3))
        #expect(Int(bitPattern: located.offset) == 4)
        #expect(located.description == "at offset \(located.offset): \(located.error)")
    }

    @Test
    func `map transforms the error and keeps the offset`() {
        let located = Diagnostic.Located(Failure.predicateFailed(description: "digit"), at: position(7))
        let mapped = located.map { _ in Failure.countTooLow(expected: 1, got: 0) }
        #expect(mapped.error == .countTooLow(expected: 1, got: 0))
        #expect(mapped.offset == located.offset)
    }

    @Test(arguments: [
        Diagnostic.Style.compacted,
        Diagnostic.Style.expanded(),
        Diagnostic.Style.caret,
        Diagnostic.Style.rich,
    ])
    func `formatted formats the wrapper at its offset`(_ style: Diagnostic.Style) {
        let source = Diagnostic.File(content: "let x = 1\nlet y = ?\n")
        let located = Diagnostic.Located(Failure.literalMismatch(expected: "1", found: "?"), at: position(18))
        #expect(located.formatted(in: source, style: style) == Diagnostic.format(located, at: located.offset, in: source, style: style))
    }

    @Test
    func `formatted defaults to the expanded style`() {
        let source = Diagnostic.File(content: "abc\ndef\n")
        let located = Diagnostic.Located(Failure.byteMismatch(expected: [0x61], found: [0x64]), at: position(4))
        #expect(located.formatted(in: source) == Diagnostic.format(located, at: located.offset, in: source, style: .expanded()))
    }

    @Test
    func `offsets are UTF-8 bytes, so a multibyte character before the error shifts the column`() {
        let source = Diagnostic.File(content: "é = ?")
        let location = source.location(at: position(5))
        #expect(location.line == 1)
        #expect(location.column == 6)
    }

    @Test
    func `a located error is written with its offset`() {
        let located = Diagnostic.Located(Failure.expectedEnd(remaining: 3), at: position(18))
        let source = Diagnostic.File(content: "let x = 1\nlet y = ?\n")
        #expect(located.description == "at offset 18: expectedEnd(remaining: 3)")
        #expect(located.formatted(in: source, style: .compacted) == "error at 2:9: at offset 18: expectedEnd(remaining: 3)")
    }
}
