public import Difference
public import Ordinal

extension Bitset {

    @inlinable
    public func first(from start: Ordinal) -> Ordinal? {
        let start = Self.position(start)
        var index = start / UInt.bitWidth
        guard var members = word(index) else { return nil }
        members &= ~Self.low(start % UInt.bitWidth)
        while members == 0 {
            index &+= 1
            guard let word = word(index) else { return nil }
            members = word
        }
        return Self.ordinal(word: index, bit: members.trailingZeroBitCount)
    }

    @inlinable
    public func last(before end: Ordinal) -> Ordinal? {
        member(offset: -1, from: end)
    }

    @inlinable
    public func member(offset: Difference, from position: Ordinal) -> Ordinal? {
        guard let offset = Int(exactly: offset) else { return nil }
        let start = Self.position(position)
        let split = Self.low(start % UInt.bitWidth)
        return offset >= 0
            ? member(skipping: offset, from: start / UInt.bitWidth, below: split)
            : member(skippingBack: -(offset + 1), from: start / UInt.bitWidth, below: split)
    }

    @inlinable
    func member(skipping count: Int, from first: Int, below split: UInt) -> Ordinal? {
        var remaining = count
        var index = first
        while var word = word(index) {
            if index == first { word &= ~split }
            let members = word.nonzeroBitCount
            if remaining < members {
                while remaining > 0 {
                    word &= word &- 1
                    remaining &-= 1
                }
                return Self.ordinal(word: index, bit: word.trailingZeroBitCount)
            }
            remaining &-= members
            index &+= 1
        }
        return nil
    }

    @inlinable
    func member(skippingBack count: Int, from first: Int, below split: UInt) -> Ordinal? {
        var remaining = count
        var index = Swift.min(first, storage.count &- 1)
        while var word = word(index) {
            if index == first { word &= split }
            let members = word.nonzeroBitCount
            if remaining < members {
                while remaining > 0 {
                    word &= ~(1 &<< (UInt.bitWidth &- 1 &- word.leadingZeroBitCount))
                    remaining &-= 1
                }
                return Self.ordinal(word: index, bit: UInt.bitWidth &- 1 &- word.leadingZeroBitCount)
            }
            remaining &-= members
            index &-= 1
        }
        return nil
    }

    @inlinable
    static func ordinal(word index: Int, bit: Int) -> Ordinal {
        Ordinal(UInt(bitPattern: index &* UInt.bitWidth &+ bit))
    }
}
