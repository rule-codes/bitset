import Iterator

extension Bitset.Iterator {

    @inlinable
    public mutating func next() -> Ordinal? {
        while currentWord == 0 {
            guard let word = members.word(wordIndex &+ 1) else { return nil }
            wordIndex &+= 1
            currentWord = word
        }

        let bit = currentWord.trailingZeroBitCount
        currentWord &= currentWord &- 1
        return Bitset.ordinal(word: wordIndex, bit: bit)
    }
}
