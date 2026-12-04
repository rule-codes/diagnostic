public import Text

extension Diagnostic {

    public struct Located<E: Swift.Error>: Swift.Error, Sendable {

        public let error: E

        public let offset: Text.Position

        @inlinable
        public init(_ error: E, at offset: Text.Position) {
            self.error = error
            self.offset = offset
        }
    }
}

extension Diagnostic.Located: Equatable where E: Equatable {}

extension Diagnostic.Located: Hashable where E: Hashable {}

extension Diagnostic.Located: CustomStringConvertible {

    public var description: String {
        "at offset \(offset): \(error)"
    }
}

extension Diagnostic.Located {

    @inlinable
    public func map<NewE: Swift.Error>(
        _ transform: (E) -> NewE
    ) -> Diagnostic.Located<NewE> {
        Diagnostic.Located<NewE>(transform(error), at: offset)
    }
}

extension Diagnostic.Located {

    public func formatted(
        in source: Diagnostic.File,
        style: Diagnostic.Style = .expanded()
    ) -> String {
        Diagnostic.format(self, at: offset, in: source, style: style)
    }
}
