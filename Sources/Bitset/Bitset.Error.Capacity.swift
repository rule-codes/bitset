extension Bitset.Error {
    public struct Capacity: Sendable, Equatable {

        @inlinable
        public init() {}
    }
}

extension Bitset.Error.Capacity: Swift.Hashable {}
