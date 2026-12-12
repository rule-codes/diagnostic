#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Diagnostic
    import Testing

    extension Allocations {
        @Test
        func `File keeps the start of each line`() {
            Self.record("Diagnostic.File.init(content:filename:)", expected: 1) {
                Benchmark.consume(Diagnostic.File(content: "first\nsecond\n"))
            }
        }
    }
#endif
