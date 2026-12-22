extension Bitset {
    public enum Error: Swift::Error, Equatable {

        case bounds(Bounds)

        case invalidCapacity(Capacity)
    }
}

extension Bitset.Error {
}

extension Bitset.Error: Swift.Hashable {}
