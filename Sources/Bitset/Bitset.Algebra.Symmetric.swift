extension Bitset.Algebra {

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

extension Bitset.Algebra.Symmetric {

    @inlinable
    public func difference(_ other: Bitset) -> Bitset {
        var result = Bitset(__storage: storage, capacity: capacity)
        result.formSymmetricDifference(other)
        return result
    }
}

extension Bitset.Algebra.Symmetric: Swift.Equatable {}
extension Bitset.Algebra.Symmetric: Swift.Hashable {}
