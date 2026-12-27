import Diagnostic
import Source
import Testing
import Text

private struct Failure: Swift.Error, CustomStringConvertible {
    var description: String { "expected a value" }
}

extension `Diagnostic Tests` {
    @Suite
    struct Format {

        private static let rule = String(repeating: "=", count: 80)

        private static func format(_ style: Diagnostic.Style, filename: String? = "a.swift") -> String {
            let source = Diagnostic.File(content: "let x = 1\nlet y = ?\n", filename: filename)
            return Diagnostic.format(Failure(), at: Text.Position(_unchecked: Ordinal(18)), in: source, style: style)
        }

        @Test
        func `compacted writes one line`() {
            #expect(Self.format(.compacted) == "a.swift:2:9: error: expected a value")
            #expect(Self.format(.compacted, filename: nil) == "error at 2:9: expected a value")
        }

        @Test
        func `expanded writes the lines around the position`() {
            #expect(Self.format(.expanded()) == "error: expected a value\n  --> a.swift:2:9\n   |\n   1| let x = 1\n   2| let y = ?\n   |         ^\n   |")
            #expect(Self.format(.expanded(contextLines: 0), filename: nil) == "error: expected a value\n  --> line 2, column 9\n   |\n   2| let y = ?\n   |         ^\n   |")
        }

        @Test
        func `caret writes the line and the caret`() {
            #expect(Self.format(.caret) == "let y = ?\n        ^ error: expected a value")
        }

        @Test
        func `rich writes a header, the error and the lines`() {
            #expect(
                Self.format(.rich) == "\(Self.rule)\nERROR in a.swift at line 2, column 9\n\(Self.rule)\n\nexpected a value\n\n    1: let x = 1\n>>> 2: let y = ?\n               ^^^\n\n\(Self.rule)"
            )
            #expect(
                Self.format(.rich, filename: nil)
                    == "\(Self.rule)\nERROR at line 2, column 9, offset 18\n\(Self.rule)\n\nexpected a value\n\n    1: let x = 1\n>>> 2: let y = ?\n               ^^^\n\n\(Self.rule)"
            )
        }

        private static func excerpt(_ style: Diagnostic.Style, at offset: Text.Position) -> [Substring] {
            let source = Diagnostic.File(content: "a\nb\nc\nd\ne\nf\ng\nh\ni")
            return Diagnostic.format(Failure(), at: offset, in: source, style: style).split(separator: "\n")
        }

        @Test
        func `expanded stops at the ends of the file, however many lines are asked`() {
            #expect(Self.excerpt(.expanded(contextLines: 1), at: 8).dropFirst(3) == ["   4| d", "   5| e", "   | ^", "   6| f", "   |"])
            #expect(Self.excerpt(.expanded(contextLines: .max), at: 2) == Self.excerpt(.expanded(contextLines: 9), at: 2))
            #expect(Self.excerpt(.expanded(contextLines: .max), at: 16).count == 14)
        }

        @Test
        func `rich writes three lines on each side of the position`() {
            #expect(Self.excerpt(.rich, at: 8).dropFirst(4).dropLast() == ["    2: b", "    3: c", "    4: d", ">>> 5: e", "       ^^^", "    6: f", "    7: g", "    8: h"])
        }

        @Test
        func `a line number of more than three digits takes no padding`() {
            let source = Diagnostic.File(content: String(repeating: "\n", count: 999) + "x")
            let text = Diagnostic.format(Failure(), at: 999, in: source, style: .expanded(contextLines: 0))
            #expect(text == "error: expected a value\n  --> line 1000, column 1\n   |\n 1000| x\n   | ^\n   |")
        }
    }
}
