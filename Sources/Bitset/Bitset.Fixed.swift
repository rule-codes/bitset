public import Cardinal
public import Ordinal

extension Bitset {

    public struct Fixed: Sendable {
        @usableFromInline
        var members: Bitset

        @inlinable
        public init(capacity: Cardinal) throws(Bitset.Fixed.Error) {
            try self.init(bits: Int(bitPattern: capacity))
        }

        @usableFromInline
        init(bits capacity: Int) throws(Bitset.Fixed.Error) {
            guard capacity >= 0 else {
                throw .invalidCapacity(.init())
            }
            self.members = Bitset(zeroed: capacity)
        }
    }
}

extension Bitset.Fixed {
    @inlinable
    public var capacity: Int { members.capacity }
}

extension Bitset.Fixed {

    @inlinable
    public var count: Int { members.count }

    @inlinable
    public var isEmpty: Bool { members.isEmpty }
}

extension Bitset.Fixed {

    @inlinable
    public func contains(_ member: Ordinal) -> Bool {
        contains(bit: Int(bitPattern: member))
    }

    @inlinable
    func contains(bit member: Int) -> Bool {
        members.contains(bit: member)
    }
}

extension Bitset.Fixed {

    @inlinable
    @discardableResult
    public mutating func insert(_ member: Ordinal) throws(Bitset.Fixed.Error) -> Bool {
        try insert(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func insert(bit member: Int) throws(Bitset.Fixed.Error) -> Bool {
        guard member >= 0 else {
            throw .bounds(.init(bit: member, capacity: capacity))
        }
        guard member < capacity else {
            throw .overflow(.init())
        }
        return members.set(bit: member)
    }

    @inlinable
    @discardableResult
    public mutating func remove(_ member: Ordinal) throws(Bitset.Fixed.Error) -> Bool {
        try remove(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func remove(bit member: Int) throws(Bitset.Fixed.Error) -> Bool {
        guard member >= 0 && member < capacity else {
            throw .bounds(.init(bit: member, capacity: capacity))
        }
        return members.unset(bit: member)
    }

    @inlinable
    public mutating func removeAll() {
        members.removeAll()
    }
}

extension Bitset.Fixed {

    @inlinable
    public func forEach(_ body: (Ordinal) -> Void) {
        members.forEach(body)
    }
}

extension Bitset.Fixed: Swift::Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.capacity == rhs.capacity && lhs.members.storage == rhs.members.storage
    }
}

extension Bitset.Fixed: Swift::Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        hasher.combine(capacity)
        hasher.combine(members)
    }
}

extension Bitset.Fixed {

    public init(
        capacity: Cardinal,
        @Bitset.Builder _ builder: () -> [Int]
    ) throws(Bitset.Fixed.Error) {
        try self.init(capacity: capacity)
        try insert(bits: builder())
    }

    @usableFromInline
    mutating func insert(bits members: [Int]) throws(Bitset.Fixed.Error) {
        for member in members {
            _ = try insert(bit: member)
        }
    }
}
