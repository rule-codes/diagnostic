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
    }
}
