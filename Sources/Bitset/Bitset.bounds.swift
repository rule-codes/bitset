public import Cardinal
public import Ordinal

extension Bitset {

    @inlinable
    public mutating func formUnion(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        guard lower < upper else { return }
        extend(toWordCount: Self.storageWordCount(for: upper), capacity: upper)
        for index in (lower / UInt.bitWidth)..<Self.storageWordCount(for: upper) {
            storage[index] |= Self.mask(word: index, from: lower, to: upper)
        }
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
        for index in words(from: lower, to: upper) {
            storage[index] &= ~Self.mask(word: index, from: lower, to: upper)
        }
    }

    @inlinable
    public mutating func formSymmetricDifference(_ range: Swift.Range<Ordinal>) {
        let (lower, upper) = Self.bounds(range)
        guard lower < upper else { return }
        extend(toWordCount: Self.storageWordCount(for: upper), capacity: upper)
        for index in (lower / UInt.bitWidth)..<Self.storageWordCount(for: upper) {
            storage[index] ^= Self.mask(word: index, from: lower, to: upper)
        }
    }

    @inlinable
    public func count(in range: Swift.Range<Ordinal>) -> Cardinal {
        let (lower, upper) = Self.bounds(range)
        var total = 0
        for index in words(from: lower, to: upper) {
            total += (storage[index] & Self.mask(word: index, from: lower, to: upper)).nonzeroBitCount
        }
        return Cardinal(UInt(total))
    }

    @usableFromInline
    static func bounds(_ range: Swift.Range<Ordinal>) -> (Int, Int) {
        (position(range.lowerBound), position(range.upperBound))
    }

    @usableFromInline
    static func position(_ ordinal: Ordinal) -> Int {
        Int(clamping: UInt(bitPattern: Int(bitPattern: ordinal)))
    }

    @usableFromInline
    func words(from lower: Int, to upper: Int) -> Swift.Range<Int> {
        let end = Swift.min(storage.count, upper / UInt.bitWidth + (upper % UInt.bitWidth == 0 ? 0 : 1))
        return Swift.min(lower / UInt.bitWidth, end)..<end
    }

    @usableFromInline
    static func mask(word index: Int, from lower: Int, to upper: Int) -> UInt {
        let base = index * UInt.bitWidth
        return low(upper - base) & ~low(lower - base)
    }

    @usableFromInline
    static func low(_ length: Int) -> UInt {
        guard length > 0 else { return 0 }
        guard length < UInt.bitWidth else { return ~0 }
        return (1 &<< length) &- 1
    }
}
