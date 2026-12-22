extension Bitset.Fixed.Algebra {

    public struct Symmetric: Sendable {
        @usableFromInline
        let storage: ContiguousArray<UInt>

        @usableFromInline
        let capacity: Int

        @usableFromInline
        init(storage: ContiguousArray<UInt>, capacity: Int) {
            self.storage = storage
            self.capacity = capacity
        }
    }
}

extension Bitset.Fixed.Algebra.Symmetric {

    @inlinable
    public func difference(_ other: Bitset.Fixed) -> Bitset.Fixed {
        precondition(capacity == other.capacity)
        var resultStorage = storage
        for i in resultStorage.indices {
            resultStorage[i] ^= other.storage[i]
        }
        return Bitset.Fixed(__storage: resultStorage, capacity: capacity)
    }
}

extension Bitset.Fixed.Algebra.Symmetric: Swift.Equatable {}
extension Bitset.Fixed.Algebra.Symmetric: Swift.Hashable {}
