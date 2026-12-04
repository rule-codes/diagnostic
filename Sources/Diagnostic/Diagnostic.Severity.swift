extension Diagnostic {

    public enum Severity: Int, Sendable, Hashable, Comparable, CaseIterable {
        case error
        case warning
        case note
        case remark
    }
}

#if !hasFeature(Embedded)
    extension Diagnostic.Severity: Codable {

        @inlinable
        public init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            let rawValue = try container.decode(Int.self)
            guard let severity = Self(rawValue: rawValue) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Invalid diagnostic severity raw value."
                )
            }
            self = severity
        }

        @inlinable
        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(rawValue)
        }
    }
#endif

extension Diagnostic.Severity {

    public static func < (lhs: Self, rhs: Self) -> Bool {

        lhs.rawValue < rhs.rawValue
    }
}
