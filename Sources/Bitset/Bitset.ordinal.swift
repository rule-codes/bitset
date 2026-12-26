public import Difference
public import Ordinal

extension Bitset {

    @inlinable
    public func first(from start: Ordinal) -> Ordinal? {
        let start = Self.position(start)
        var index = start / UInt.bitWidth
        guard index < storage.count else { return nil }
        var word = storage[index] & ~Self.low(start - index * UInt.bitWidth)
        while word == 0 {
            index &+= 1
            guard index < storage.count else { return nil }
            word = storage[index]
        }
        return Self.ordinal(word: index, bit: word.trailingZeroBitCount)
    }

    @inlinable
    public func last(before end: Ordinal) -> Ordinal? {
        member(offset: -1, from: end)
    }

    @inlinable
    public func member(offset: Difference, from position: Ordinal) -> Ordinal? {
        guard let offset = Int(exactly: offset) else { return nil }
        let start = Self.position(position)
        let first = Swift.min(start / UInt.bitWidth, storage.count)
        let split = Self.low(start - first * UInt.bitWidth)

        if offset >= 0 {
            var remaining = offset
            var index = first
            while index < storage.count {
                var word = storage[index]
                if index == first { word &= ~split }
                let count = word.nonzeroBitCount
                if remaining < count {
                    for _ in 0..<remaining { word &= word &- 1 }
                    return Self.ordinal(word: index, bit: word.trailingZeroBitCount)
                }
                remaining -= count
                index += 1
            }
        } else {
            var remaining = -(offset + 1)
            var index = Swift.min(first, storage.endIndex - 1)
            while index >= 0 {
                var word = storage[index]
                if index == first { word &= split }
                let count = word.nonzeroBitCount
                if remaining < count {
                    for _ in 0..<remaining {
                        word &= ~(1 &<< (UInt.bitWidth - 1 - word.leadingZeroBitCount))
                    }
                    return Self.ordinal(word: index, bit: UInt.bitWidth - 1 - word.leadingZeroBitCount)
                }
                remaining -= count
                index -= 1
            }
        }
        return nil
    }

    @usableFromInline
    static func ordinal(word index: Int, bit: Int) -> Ordinal {
        Ordinal(UInt(bitPattern: index * UInt.bitWidth + bit))
    }
}
