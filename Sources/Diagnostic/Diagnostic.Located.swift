public import Text

extension Diagnostic {

    public struct Located<E: Swift.Error>: Swift.Error {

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
        let message = self.message
        var text = String()
        text.reserveCapacity(message.capacity)
        message.append(to: &text)
        return text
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
        Diagnostic.format(message, at: offset, in: source, style: style)
    }
}

extension Diagnostic.Located {

    private var message: Diagnostic.Message {
        Diagnostic.Message(offset: offset, reason: "\(error)")
    }
}
