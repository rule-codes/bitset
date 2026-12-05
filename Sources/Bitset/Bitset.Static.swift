public import Ordinal

extension Bitset {

    public struct Static<let wordCount: Int>: Sendable {
        @usableFromInline
        var storage: InlineArray<wordCount, UInt>

        @inlinable
        public init() {
            _ = Self.capacity
            self.storage = InlineArray(repeating: 0)
        }

        @usableFromInline
        init(__storage: InlineArray<wordCount, UInt>) {
            self.storage = __storage
        }
    }
}

extension Bitset.Static {
    @usableFromInline
    static var bitsPerWord: Int { UInt.bitWidth }

    @inlinable
    public static var capacity: Int {
        guard let capacity = Bitset.bitCapacity(forWordCount: wordCount) else {
            preconditionFailure("Word count must have a nonnegative representable bit capacity")
        }
        return capacity
    }
}

extension Bitset.Static {

    @inlinable
    public var capacity: Int { Self.capacity }

    @inlinable
    public var count: Int {
        var total = 0
        (0..<wordCount).forEach { i in
            total += storage[i].nonzeroBitCount
        }
        return total
    }

    @inlinable
    public var isEmpty: Bool {
        !(0..<wordCount).contains { storage[$0] != 0 }
    }
}

extension Bitset.Static {

    @inlinable
    public func contains(_ member: Ordinal) -> Bool {
        contains(bit: Int(bitPattern: member))
    }

    @available(
        *,
        deprecated,
        message: "rewrite: contains(Ordinal(UInt(bitPattern: $0)))"
    )
    @_disfavoredOverload
    @inlinable
    public func contains(_ member: Int) -> Bool {
        contains(bit: member)
    }

    @usableFromInline
    func contains(bit member: Int) -> Bool {
        guard member >= 0 && member < Self.capacity else { return false }
        let wordIndex = member / Self.bitsPerWord
        let bitIndex = member % Self.bitsPerWord
        let mask: UInt = 1 << bitIndex
        return (storage[wordIndex] & mask) != 0
    }
}

extension Bitset.Static {

    @inlinable
    @discardableResult
    public mutating func insert(_ member: Ordinal) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try insert(bit: Int(bitPattern: member))
    }

    @available(
        *,
        deprecated,
        message: "rewrite: insert(Ordinal(UInt(bitPattern: $0)))"
    )
    @_disfavoredOverload
    @inlinable
    @discardableResult
    public mutating func insert(_ member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try insert(bit: member)
    }

    @usableFromInline
    @discardableResult
    mutating func insert(bit member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        guard member >= 0 && member < Self.capacity else {
            if member >= Self.capacity {
                throw .overflow(.init())
            }
            throw .bounds(.init(bit: member, capacity: Self.capacity))
        }
        let wordIndex = member / Self.bitsPerWord
        let bitIndex = member % Self.bitsPerWord
        let mask: UInt = 1 << bitIndex
        let wasSet = (storage[wordIndex] & mask) != 0
        storage[wordIndex] |= mask
        return !wasSet
    }

    @inlinable
    @discardableResult
    public mutating func remove(_ member: Ordinal) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try remove(bit: Int(bitPattern: member))
    }

    @available(
        *,
        deprecated,
        message: "rewrite: remove(Ordinal(UInt(bitPattern: $0)))"
    )
    @_disfavoredOverload
    @inlinable
    @discardableResult
    public mutating func remove(_ member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try remove(bit: member)
    }

    @usableFromInline
    @discardableResult
    mutating func remove(bit member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        guard member >= 0 && member < Self.capacity else {
            throw .bounds(.init(bit: member, capacity: Self.capacity))
        }
        let wordIndex = member / Self.bitsPerWord
        let bitIndex = member % Self.bitsPerWord
        let mask: UInt = 1 << bitIndex
        let wasSet = (storage[wordIndex] & mask) != 0
        storage[wordIndex] &= ~mask
        return wasSet
    }

    @inlinable
    public mutating func removeAll() {
        (0..<wordCount).forEach { i in
            storage[i] = 0
        }
    }
}

extension Bitset.Static {

    @inlinable
    public func forEach(_ body: (Int) -> Void) {
        (0..<wordCount).forEach { wordIndex in
            var word = storage[wordIndex]
            while word != 0 {
                let bitIndex = word.trailingZeroBitCount
                let globalIndex = wordIndex * Self.bitsPerWord + bitIndex
                body(globalIndex)
                word &= word - 1
            }
        }
    }
}

extension Bitset.Static: Swift::Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        !(0..<wordCount).contains { lhs.storage[$0] != rhs.storage[$0] }
    }
}

extension Bitset.Static: Swift::Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        (0..<wordCount).forEach { i in
            hasher.combine(storage[i])
        }
    }
}

extension Bitset.Static {

    public init(
        @Bitset.Builder _ builder: () -> [Int]
    ) throws(Bitset.Static<wordCount>.Error) {
        let members = builder()
        self.init()
        for member in members {
            _ = try insert(bit: member)
        }
    }
}
