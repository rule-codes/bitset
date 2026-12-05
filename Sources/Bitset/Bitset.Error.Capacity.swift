extension Bitset.Error {
    public struct Capacity: Sendable, Equatable {

        @inlinable
        public init() {}
    }
}

extension Bitset.Error {
    @available(*, deprecated, renamed: "Capacity")
    public typealias InvalidCapacity = Capacity
}
