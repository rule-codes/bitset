extension Bitset.Fixed {

    @inlinable
    public var algebra: Algebra {
        Algebra(self)
    }
}

extension Bitset.Fixed {

    public struct Algebra: Sendable {
        @usableFromInline
        let operand: Bitset.Fixed

        @usableFromInline
        init(_ operand: Bitset.Fixed) {
            self.operand = operand
        }
    }
}

extension Bitset.Fixed.Algebra {

    @inlinable
    public func union(_ other: Bitset.Fixed) -> Bitset.Fixed {
        var result = operand
        result.members.formUnion(other.members)
        return result
    }

    @inlinable
    public func intersection(_ other: Bitset.Fixed) -> Bitset.Fixed {
        var result = operand
        result.members.formIntersection(other.members)
        return result
    }

    @inlinable
    public func subtract(_ other: Bitset.Fixed) -> Bitset.Fixed {
        var result = operand
        result.members.subtract(other.members)
        return result
    }

    @inlinable
    public var symmetric: Symmetric {
        Symmetric(operand)
    }
}

extension Bitset.Fixed {

    @inlinable
    public mutating func form(_ operation: (Algebra) -> Bitset.Fixed) {
        self = operation(algebra)
    }
}

extension Bitset.Fixed.Algebra: Swift.Equatable {}
extension Bitset.Fixed.Algebra: Swift.Hashable {}
