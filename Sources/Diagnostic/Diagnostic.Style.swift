extension Diagnostic {
    public enum Style: Sendable {

        case compacted

        case expanded(contextLines: Int = 2)

        case caret

        case rich
    }
}
