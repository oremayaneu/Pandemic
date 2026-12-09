private extension String {
    // 全ての単語の間に Unicode WORD JOINER を挿入する
    func insertWordJoiners() -> String {
        let wordJoiner = "\u{2060}"
        let characters = self.map { String($0) }
        let modifiedString = characters.joined(separator: wordJoiner)
        return modifiedString
    }
}
