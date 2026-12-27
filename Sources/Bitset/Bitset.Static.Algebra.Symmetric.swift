extension Bitset.Static.Algebra {

    public struct Symmetric: Sendable {
        @usableFromInline
        let operand: Bitset.Static<wordCount>

        @usableFromInline
        init(_ operand: Bitset.Static<wordCount>) {
            self.operand = operand
        }
    }
}

extension Bitset.Static.Algebra.Symmetric {

    @inlinable
    public func difference(_ other: Bitset.Static<wordCount>) -> Bitset.Static<wordCount> {
        operand.merged(other) { $0 ^ $1 }
    }
}
