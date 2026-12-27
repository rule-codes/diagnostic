extension Diagnostic {
    public enum Style: Sendable {

        case compacted

        case expanded(contextLines: UInt = 2)

        case caret

        case rich
    }
}

extension Diagnostic.Style: Swift.Equatable {}
extension Diagnostic.Style: Swift.Hashable {}
