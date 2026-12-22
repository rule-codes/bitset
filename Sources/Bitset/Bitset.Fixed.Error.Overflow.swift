extension Bitset.Fixed.Error {
    public struct Overflow: Sendable, Equatable {

        @inlinable
        public init() {}
    }
}

extension Bitset.Fixed.Error.Overflow: Swift.Hashable {}
