extension Bitset.Fixed.Algebra {

    public struct Symmetric: Sendable {
        @usableFromInline
        let operand: Bitset.Fixed

        @usableFromInline
        init(_ operand: Bitset.Fixed) {
            self.operand = operand
        }
    }
}

extension Bitset.Fixed.Algebra.Symmetric {

    @inlinable
    public func difference(_ other: Bitset.Fixed) -> Bitset.Fixed {
        var result = operand
        result.members.formSymmetricDifference(other.members)
        return result
    }
}

extension Bitset.Fixed.Algebra.Symmetric: Swift.Equatable {}
extension Bitset.Fixed.Algebra.Symmetric: Swift.Hashable {}
