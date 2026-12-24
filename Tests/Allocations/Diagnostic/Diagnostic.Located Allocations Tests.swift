#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Diagnostic
    import Testing
    import Text

    private struct Unexpected: Swift.Error, CustomStringConvertible {
        var description: String { "expected a value" }
    }

    extension Allocations {
        private static let offset: Text.Position = 18
        private static let source: Diagnostic.File = Diagnostic.File(content: "let x = 1\nlet y = ?\n", filename: "main.swift")

        @Test
        func `A located error is described in one string`() {
            let located = Diagnostic.Located(Unexpected(), at: Self.offset)
            Self.record("Diagnostic.Located.description", expected: 1) {
                Benchmark.consume(located.description)
            }
        }

        @Test
        func `A located error is formatted in one string`() {
            let located = Diagnostic.Located(Unexpected(), at: Self.offset)
            Self.record("Diagnostic.Located.formatted(in:style:)", expected: 1) {
                Benchmark.consume(located.formatted(in: Self.source))
            }
        }

        @Test
        func `An error is formatted in one string`() {
            Self.record("Diagnostic.format(_:at:in:style:)", expected: 1) {
                Benchmark.consume(Diagnostic.format(Unexpected(), at: Self.offset, in: Self.source) as String)
            }
        }
    }
#endif
