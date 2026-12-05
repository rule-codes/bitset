import Iterator

extension Bitset.Iterator {

    @inlinable
    public mutating func next() -> Int? {
        guard wordIndex < storage.count else { return nil }
        while currentWord == 0 {
            wordIndex += 1
            guard wordIndex < storage.count else { return nil }
            currentWord = storage[wordIndex]
        }

        let bit = currentWord.trailingZeroBitCount
        currentWord &= currentWord &- 1
        let member = wordIndex * UInt.bitWidth + bit
        return member < capacity ? member : nil
    }
}
