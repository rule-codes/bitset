extension Bitset.Fixed {
    public enum Error: Swift::Error, Equatable {

        case bounds(Bounds)

        case invalidCapacity(Capacity)

        case overflow(Overflow)
    }
}

extension Bitset.Fixed.Error {
}

extension Bitset.Fixed.Error: Swift.Hashable {}
