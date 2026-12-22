public import Cardinal
public import Ordinal

extension Bitset.Fixed.Error {
    public struct Bounds: Sendable, Equatable {

        public let member: Int

        public let capacity: Int

        @inlinable
        public init(member: Ordinal, capacity: Cardinal) {
            self.member = Int(bitPattern: member)
            self.capacity = Int(bitPattern: capacity)
        }

        @usableFromInline
        init(bit member: Int, capacity: Int) {
            self.member = member
            self.capacity = capacity
        }
    }
}

extension Bitset.Fixed.Error.Bounds: Swift.Hashable {}
