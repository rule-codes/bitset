extension Bitset.Fixed.Error {
    public struct Capacity: Sendable, Equatable {

        @inlinable
        public init() {}
    }
}

extension Bitset.Fixed.Error {
    @available(*, deprecated, renamed: "Capacity")
    public typealias InvalidCapacity = Capacity
}
