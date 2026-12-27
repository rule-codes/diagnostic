import Diagnostic
import Source
import Testing

enum `Diagnostic.Record Tests` {}

extension `Diagnostic.Record Tests` {
    @Suite
    struct Test {
        @Suite struct Unit {}
    }
}

extension `Diagnostic.Record Tests`.Test.Unit {
    @Test
    func `Record stores location severity identifier and message`() {
        let location = Source.Location(
            fileID: "Module/File.swift",
            filePath: "/abs/Module/File.swift",
            line: 42,
            column: 7
        )
        let record = Diagnostic.Record(
            location: location,
            severity: .warning,
            identifier: "unchecked_call_site",
            message: "test"
        )
        #expect(record.location == location)
        #expect(record.severity == .warning)
        #expect(record.identifier == "unchecked_call_site")
        #expect(record.message == "test")
    }

    @Test
    func `Records sort by location then severity then identifier`() {
        let earlier = Source.Location(fileID: "A", line: 1, column: 1)
        let later = Source.Location(fileID: "A", line: 5, column: 1)
        let a = Diagnostic.Record(
            location: earlier,
            severity: .warning,
            identifier: "r1",
            message: "m"
        )
        let b = Diagnostic.Record(location: later, severity: .error, identifier: "r1", message: "m")
        #expect(a < b)
    }

    @Test
    func `At one location an error sorts before a warning`() {
        let location = Source.Location(fileID: "A", line: 1, column: 1)
        let warning = Diagnostic.Record(location: location, severity: .warning, identifier: "a", message: "m")
        let error = Diagnostic.Record(location: location, severity: .error, identifier: "b", message: "m")
        #expect([warning, error].sorted() == [error, warning])
    }

    @Test
    func `At one location and severity the identifier orders before the message`() {
        let location = Source.Location(fileID: "A", line: 1, column: 1)
        let first = Diagnostic.Record(location: location, severity: .error, identifier: "a", message: "z")
        let second = Diagnostic.Record(location: location, severity: .error, identifier: "b", message: "a")
        #expect([second, first].sorted() == [first, second])
    }

    @Test
    func `Same location severity and id with different message orders by message`() {
        let location = Source.Location(fileID: "A", line: 1, column: 1)
        let a = Diagnostic.Record(
            location: location,
            severity: .warning,
            identifier: "r",
            message: "alpha"
        )
        let b = Diagnostic.Record(
            location: location,
            severity: .warning,
            identifier: "r",
            message: "beta"
        )
        #expect(a < b)
    }

    @Test
    func `Hashable equality round-trips`() {
        let location = Source.Location(fileID: "A", line: 1, column: 1)
        let record = Diagnostic.Record(
            location: location,
            severity: .error,
            identifier: "r1",
            message: "m"
        )
        let same = Diagnostic.Record(
            location: location,
            severity: .error,
            identifier: "r1",
            message: "m"
        )
        #expect(record == same)
        #expect(record.hashValue == same.hashValue)
    }

    @Test
    func `Description renders as colon-separated form`() {
        let location = Source.Location(fileID: "Module/File.swift", line: 42, column: 7)
        let record = Diagnostic.Record(
            location: location,
            severity: .warning,
            identifier: "r1",
            message: "msg"
        )
        #expect(record.description == "Module/File.swift:42:7: warning: r1: msg")
    }
}

extension `Diagnostic.Record Tests`.Test.Unit {
    @Test
    func `Description writes each severity by its wire token`() {
        let location = Source.Location(fileID: "a.swift", line: 2, column: 9)
        let records = Diagnostic.Severity.allCases.map {
            Diagnostic.Record(location: location, severity: $0, identifier: "rule", message: "message").description
        }
        #expect(records == ["error", "warning", "note", "remark"].map { "a.swift:2:9: \($0): rule: message" })
    }
}
