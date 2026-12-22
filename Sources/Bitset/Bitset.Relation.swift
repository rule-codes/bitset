extension Bitset {

    @inlinable
    public var relation: Relation {
        Relation(storage: storage, capacity: storedCapacity)
    }
}

extension Bitset {

    public struct Relation: Sendable {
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

extension Bitset.Relation {

    @inlinable
    public func isSubset(of other: Bitset) -> Bool {
        !storage.indices.contains { i in
            let otherWord = i < other.storage.count ? other.storage[i] : 0
            return (storage[i] & ~otherWord) != 0
        }
    }

    @inlinable
    public func isSuperset(of other: Bitset) -> Bool {
        other.relation.isSubset(of: Bitset(__storage: storage, capacity: capacity))
    }

    @inlinable
    public func isDisjoint(with other: Bitset) -> Bool {
        !zip(storage, other.storage).contains { ($0 & $1) != 0 }
    }
}

extension Bitset.Relation: Swift.Equatable {}
extension Bitset.Relation: Swift.Hashable {}
