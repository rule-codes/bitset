extension Bitset.Static {

    @inlinable
    public var algebra: Algebra {
        Algebra(self)
    }
}

extension Bitset.Static {

    public struct Algebra: Sendable {
        @usableFromInline
        let operand: Bitset.Static<wordCount>

        @usableFromInline
        init(_ operand: Bitset.Static<wordCount>) {
            self.operand = operand
        }
    }
}

extension Bitset.Static.Algebra {

    @inlinable
    public func union(_ other: Bitset.Static<wordCount>) -> Bitset.Static<wordCount> {
        operand.merged(other) { $0 | $1 }
    }

    @inlinable
    public func intersection(_ other: Bitset.Static<wordCount>) -> Bitset.Static<wordCount> {
        operand.merged(other) { $0 & $1 }
    }

    @inlinable
    public func subtract(_ other: Bitset.Static<wordCount>) -> Bitset.Static<wordCount> {
        operand.merged(other) { $0 & ~$1 }
    }

    @inlinable
    public var symmetric: Symmetric {
        Symmetric(operand)
    }
}

extension Bitset.Static {

    @inlinable
    public mutating func form(_ operation: (Algebra) -> Bitset.Static<wordCount>) {
        self = operation(algebra)
    }
}
