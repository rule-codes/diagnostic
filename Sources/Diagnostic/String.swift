extension String {

    mutating func appendSpaces(_ count: Int) {
        for _ in 0..<max(0, count) {
            self += " "
        }
    }
}
