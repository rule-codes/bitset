extension Bitset {

    @inlinable
    public var algebra: Algebra {
        Algebra(storage: storage, capacity: storedCapacity)
    }
}

extension Bitset {

    public struct Algebra: Sendable {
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

extension Bitset.Algebra {

    @inlinable
    public func union(_ other: Bitset) -> Bitset {
        var result = Bitset(__storage: storage, capacity: capacity)
        result.formUnion(other)
        return result
    }

    @inlinable
    public func intersection(_ other: Bitset) -> Bitset {
        var result = Bitset(__storage: storage, capacity: capacity)
        result.formIntersection(other)
        return result
    }

    @inlinable
    public func subtract(_ other: Bitset) -> Bitset {
        var result = Bitset(__storage: storage, capacity: capacity)
        result.subtract(other)
        return result
    }

    @inlinable
    public var symmetric: Symmetric {
        Symmetric(storage: storage, capacity: capacity)
    }
}

extension Bitset {

    @inlinable
    public mutating func form(_ operation: (Algebra) -> Bitset) {
        self = operation(algebra)
    }
}

extension Bitset.Algebra: Swift.Equatable {}
extension Bitset.Algebra: Swift.Hashable {}
