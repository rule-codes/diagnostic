public import Source
public import Text

public enum Diagnostic {}

extension Diagnostic {

    #if hasFeature(Embedded)
        /// Embedded Swift cannot describe an arbitrary value, so there the error describes itself.
        public static func format<E: Swift.Error & CustomStringConvertible>(
            _ error: E,
            at offset: Text.Position,
            in source: File,
            style: Style = .expanded()
        ) -> String {
            format(message: error.description, at: offset, in: source, style: style)
        }
    #else
        public static func format<E: Swift.Error>(
            _ error: E,
            at offset: Text.Position,
            in source: File,
            style: Style = .expanded()
        ) -> String {
            format(message: String(describing: error), at: offset, in: source, style: style)
        }
    #endif

    @usableFromInline
    static func format(
        message errorMessage: String,
        at offset: Text.Position,
        in source: File,
        style: Style
    ) -> String {
        let location = source.location(at: offset)

        switch style {
        case .compact:
            return formatCompact(error: errorMessage, location: location, source: source)

        case .expanded(let contextLines):
            return formatExpanded(
                error: errorMessage,
                location: location,
                source: source,
                contextLines: contextLines
            )

        case .caret:
            return formatCaret(error: errorMessage, location: location, source: source)

        case .rich:
            return formatRich(
                error: errorMessage,
                location: location,
                offset: offset,
                source: source
            )
        }
    }

    @usableFromInline
    static func padLeft(_ string: String, toLength length: Int) -> String {
        if string.count >= length {
            return string
        }
        return String(repeating: " ", count: length - string.count) + string
    }

    @usableFromInline
    static func formatCompact(
        error: String,
        location: Source.Location,
        source: File
    ) -> String {
        guard let filename = source.filename else {
            return "error at \(location.line):\(location.column): \(error)"
        }
        return "\(filename):\(location.line):\(location.column): error: \(error)"
    }

    @usableFromInline
    static func formatExpanded(
        error: String,
        location: Source.Location,
        source: File,
        contextLines: Int
    ) -> String {

        let lineInt: Int = Int(location.line.underlying)
        var lines: [String] = []

        if let filename = source.filename {
            lines.append("error: \(error)")
            lines.append("  --> \(filename):\(location.line):\(location.column)")
        } else {
            lines.append("error: \(error)")
            lines.append("  --> line \(location.line), column \(location.column)")
        }
        lines.append("   |")

        let startLine = max(1, lineInt - contextLines)
        let endLine = min(source.lineStarts.count, lineInt + contextLines)

        (startLine...endLine).forEach { lineNum in
            guard let lineContent = source.line(Text.Line.Number(UInt(lineNum))) else { return }

            let lineNumStr = padLeft(String(lineNum), toLength: 3)

            if lineNum == lineInt {
                lines.append(" \(lineNumStr)| \(lineContent)")

                let columnInt = Int(bitPattern: location.column)
                let spaces = String(repeating: " ", count: columnInt - 1)
                lines.append("   | \(spaces)^")
            } else {
                lines.append(" \(lineNumStr)| \(lineContent)")
            }
        }

        lines.append("   |")
        return lines.joined(separator: "\n")
    }

    @usableFromInline
    static func formatCaret(
        error: String,
        location: Source.Location,
        source: File
    ) -> String {

        guard let lineContent = source.line(location.line) else {
            return formatCompact(error: error, location: location, source: source)
        }

        let columnInt = Int(bitPattern: location.column)
        let spaces = String(repeating: " ", count: columnInt - 1)

        return """
            \(lineContent)
            \(spaces)^ error: \(error)
            """
    }

    @usableFromInline
    static func formatRich(
        error: String,
        location: Source.Location,
        offset: Text.Position,
        source: File
    ) -> String {

        let lineInt: Int = Int(location.line.underlying)
        var lines: [String] = []

        lines.append(
            "================================================================================"
        )
        if let filename = source.filename {
            lines.append("ERROR in \(filename) at line \(location.line), column \(location.column)")
        } else {
            lines.append(
                "ERROR at line \(location.line), column \(location.column), offset \(offset)"
            )
        }
        lines.append(
            "================================================================================"
        )
        lines.append("")
        lines.append(error)
        lines.append("")

        let startLine = max(1, lineInt - 3)
        let endLine = min(source.lineStarts.count, lineInt + 3)

        (startLine...endLine).forEach { lineNum in
            guard let lineContent = source.line(Text.Line.Number(UInt(lineNum))) else { return }

            let marker = lineNum == lineInt ? ">>>" : "   "
            lines.append("\(marker) \(lineNum): \(lineContent)")

            if lineNum == lineInt {

                let spaces = String(
                    repeating: " ",
                    count: String(lineNum).count + 5 + Int(bitPattern: location.column)
                )
                lines.append("\(spaces)^^^")
            }
        }

        lines.append("")
        lines.append(
            "================================================================================"
        )

        return lines.joined(separator: "\n")
    }
}
