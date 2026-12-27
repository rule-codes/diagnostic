extension String {

    mutating func appendSpaces(_ count: Int) {
        for _ in stride(from: 0, to: count, by: 1) {
            self += " "
        }
    }
}
