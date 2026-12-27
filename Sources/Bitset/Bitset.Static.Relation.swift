extension Bitset.Static {

    @inlinable
    public var relation: Relation {
        Relation(self)
    }
}

extension Bitset.Static {

    public struct Relation: Sendable {
        @usableFromInline
        let operand: Bitset.Static<wordCount>

        @usableFromInline
        init(_ operand: Bitset.Static<wordCount>) {
            self.operand = operand
        }
    }
}

extension Bitset.Static.Relation {

    @inlinable
    public func isSubset(of other: Bitset.Static<wordCount>) -> Bool {
        !operand.storage.indices.contains { operand.word($0) & ~other.word($0) != 0 }
    }

    @inlinable
    public func isSuperset(of other: Bitset.Static<wordCount>) -> Bool {
        other.relation.isSubset(of: operand)
    }

    @inlinable
    public func isDisjoint(with other: Bitset.Static<wordCount>) -> Bool {
        !operand.storage.indices.contains { operand.word($0) & other.word($0) != 0 }
    }
}
