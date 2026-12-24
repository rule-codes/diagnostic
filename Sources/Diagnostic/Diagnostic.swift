public import Source
public import Text

public enum Diagnostic {}

extension Diagnostic {

    #if hasFeature(Embedded)
        public static func format<E: Swift.Error & CustomStringConvertible>(
            _ error: E,
            at offset: Text.Position,
            in source: File,
            style: Style = .expanded()
        ) -> String {
            format(Message(reason: error.description), at: offset, in: source, style: style)
        }
    #else
        public static func format<E: Swift.Error>(
            _ error: E,
            at offset: Text.Position,
            in source: File,
            style: Style = .expanded()
        ) -> String {
            format(Message(reason: String(describing: error)), at: offset, in: source, style: style)
        }
    #endif

    static func format(
        _ message: Message,
        at offset: Text.Position,
        in source: File,
        style: Style
    ) -> String {
        let location = source.location(at: offset)

        switch style {
        case .compacted:
            return formatCompact(message, location: location, source: source)

        case .expanded(let contextLines):
            return formatExpanded(message, location: location, source: source, contextLines: contextLines)

        case .caret:
            return formatCaret(message, location: location, source: source)

        case .rich:
            return formatRich(message, location: location, offset: offset, source: source)
        }
    }

    private static func formatCompact(
        _ message: Message,
        location: Source.Location,
        source: File
    ) -> String {
        var text = String()
        text.reserveCapacity((source.filename?.utf8.count ?? 0) + message.capacity + 64)

        if let filename = source.filename {
            text += filename
            text += ":"
            text += "\(location.line)"
            text += ":"
            text += "\(location.column)"
            text += ": error: "
        } else {
            text += "error at "
            text += "\(location.line)"
            text += ":"
            text += "\(location.column)"
            text += ": "
        }
        message.append(to: &text)
        return text
    }

    private static func formatExpanded(
        _ message: Message,
        location: Source.Location,
        source: File,
        contextLines: Int
    ) -> String {
        let lineInt: Int = Int(location.line.underlying)
        let columnInt = Int(bitPattern: location.column)
        let startLine = max(1, lineInt - contextLines)
        let endLine = min(source.lineStarts.count, lineInt + contextLines)

        var text = String()
        text.reserveCapacity(
            source.capacity(of: startLine...endLine) + (source.filename?.utf8.count ?? 0)
                + message.capacity + columnInt + 96
        )

        text += "error: "
        message.append(to: &text)
        if let filename = source.filename {
            text += "\n  --> "
            text += filename
            text += ":"
            text += "\(location.line)"
            text += ":"
            text += "\(location.column)"
        } else {
            text += "\n  --> line "
            text += "\(location.line)"
            text += ", column "
            text += "\(location.column)"
        }
        text += "\n   |\n"

        for lineNum in (startLine...endLine) {
            guard let lineContent = source.content(of: Text.Line.Number(UInt(lineNum))) else { continue }

            let number = "\(lineNum)"
            text += " "
            text.appendSpaces(3 - number.utf8.count)
            text += number
            text += "| "
            text += lineContent
            text += "\n"

            if lineNum == lineInt {
                text += "   | "
                text.appendSpaces(columnInt - 1)
                text += "^\n"
            }
        }

        text += "   |"
        return text
    }

    private static func formatCaret(
        _ message: Message,
        location: Source.Location,
        source: File
    ) -> String {
        guard let lineContent = source.content(of: location.line) else {
            return formatCompact(message, location: location, source: source)
        }

        let columnInt = Int(bitPattern: location.column)

        var text = String()
        text.reserveCapacity(lineContent.utf8.count + columnInt + message.capacity + 16)
        text += lineContent
        text += "\n"
        text.appendSpaces(columnInt - 1)
        text += "^ error: "
        message.append(to: &text)
        return text
    }

    private static func formatRich(
        _ message: Message,
        location: Source.Location,
        offset: Text.Position,
        source: File
    ) -> String {
        let lineInt: Int = Int(location.line.underlying)
        let columnInt = Int(bitPattern: location.column)
        let startLine = max(1, lineInt - 3)
        let endLine = min(source.lineStarts.count, lineInt + 3)
        let rule = "================================================================================"

        var text = String()
        text.reserveCapacity(
            source.capacity(of: startLine...endLine) + (source.filename?.utf8.count ?? 0)
                + message.capacity + columnInt + 3 * rule.utf8.count + 128
        )

        text += rule
        if let filename = source.filename {
            text += "\nERROR in "
            text += filename
            text += " at line "
            text += "\(location.line)"
            text += ", column "
            text += "\(location.column)"
        } else {
            text += "\nERROR at line "
            text += "\(location.line)"
            text += ", column "
            text += "\(location.column)"
            text += ", offset "
            text += "\(offset)"
        }
        text += "\n"
        text += rule
        text += "\n\n"
        message.append(to: &text)
        text += "\n\n"

        for lineNum in (startLine...endLine) {
            guard let lineContent = source.content(of: Text.Line.Number(UInt(lineNum))) else { continue }

            let number = "\(lineNum)"
            text += lineNum == lineInt ? ">>> " : "    "
            text += number
            text += ": "
            text += lineContent
            text += "\n"

            if lineNum == lineInt {
                text.appendSpaces(number.utf8.count + 5 + columnInt)
                text += "^^^\n"
            }
        }

        text += "\n"
        text += rule

        return text
    }
}
