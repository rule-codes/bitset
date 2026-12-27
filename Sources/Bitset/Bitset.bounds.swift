public import Cardinal
public import Ordinal

extension Bitset {

    @inlinable
    public mutating func formUnion(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        guard lower < upper else { return }
        extend(toWordCount: Self.storageWordCount(for: upper), capacity: upper)
        update(from: lower, to: upper) { $0 |= $1 }
    }

    @inlinable
    public mutating func formIntersection(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        for index in storage.indices {
            storage[index] &= Self.mask(word: index, from: lower, to: upper)
        }
    }

    @inlinable
    public mutating func subtract(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        update(from: lower, to: upper) { $0 &= ~$1 }
    }

    @inlinable
    public mutating func formSymmetricDifference(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        guard lower < upper else { return }
        extend(toWordCount: Self.storageWordCount(for: upper), capacity: upper)
        update(from: lower, to: upper) { $0 ^= $1 }
    }

    @inlinable
    public func count(in range: Swift.Range<Ordinal>) -> Cardinal {
        let (lower, upper) = Self.bounds(range)
        let end = Self.storageWordCount(for: upper)
        var index = lower / UInt.bitWidth
        var total = 0
        while index < end, let word = word(index) {
            total &+= (word & Self.mask(word: index, from: lower, to: upper)).nonzeroBitCount
            index &+= 1
        }
        return Cardinal(UInt(bitPattern: total))
    }

    @usableFromInline
    static func bounds(_ range: Swift.Range<Ordinal>) -> (Int, Int) {
        (position(range.lowerBound), position(range.upperBound))
    }

    @usableFromInline
    static func position(_ ordinal: Ordinal) -> Int {
        Int(clamping: UInt(bitPattern: Int(bitPattern: ordinal)))
    }

    @inlinable
    mutating func update(from lower: Int, to upper: Int, _ change: (inout UInt, UInt) -> Void) {
        let end = Self.storageWordCount(for: upper)
        var index = lower / UInt.bitWidth
        while index < end, update(word: index, { change(&$0, Self.mask(word: index, from: lower, to: upper)) }) {
            index &+= 1
        }
    }

    @usableFromInline
    static func mask(word index: Int, from lower: Int, to upper: Int) -> UInt {
        let base = index &* UInt.bitWidth
        return low(upper &- base) & ~low(lower &- base)
    }

    @usableFromInline
    static func low(_ length: Int) -> UInt {
        guard length > 0 else { return 0 }
        guard length < UInt.bitWidth else { return ~0 }
        return (1 &<< length) &- 1
    }
}
