extension Bitset.Fixed {

    @inlinable
    public var relation: Relation {
        Relation(self)
    }
}

extension Bitset.Fixed {

    public struct Relation: Sendable {
        @usableFromInline
        let operand: Bitset.Fixed

        @usableFromInline
        init(_ operand: Bitset.Fixed) {
            self.operand = operand
        }
    }
}

extension Bitset.Fixed.Relation {

    @inlinable
    public func isSubset(of other: Bitset.Fixed) -> Bool {
        operand.members.relation.isSubset(of: other.members)
    }

    @inlinable
    public func isSuperset(of other: Bitset.Fixed) -> Bool {
        operand.members.relation.isSuperset(of: other.members)
    }

    @inlinable
    public func isDisjoint(with other: Bitset.Fixed) -> Bool {
        operand.members.relation.isDisjoint(with: other.members)
    }
}

extension Bitset.Fixed.Relation: Swift.Equatable {}
extension Bitset.Fixed.Relation: Swift.Hashable {}
