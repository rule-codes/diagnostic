import Text

extension Diagnostic {

    struct Message {

        var offset: Text.Position?

        let reason: String
    }
}

extension Diagnostic.Message {

    var capacity: Int {
        reason.utf8.count + 40
    }

    func append(to text: inout String) {
        if let offset {
            text += "at offset "
            text += "\(offset)"
            text += ": "
        }
        text += reason
    }
}
