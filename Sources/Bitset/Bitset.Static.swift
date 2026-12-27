public import Ordinal

extension Bitset {

    public struct Static<let wordCount: Int>: Sendable {
        @usableFromInline
        var storage: InlineArray<wordCount, UInt>

        @inlinable
        public init() {
            self.storage = InlineArray(repeating: 0)
        }
    }
}

extension Bitset.Static {
    @inlinable
    public static var capacity: Int {
        Bitset.bitCapacity(forWordCount: wordCount) ?? 0
    }
}

extension Bitset.Static {

    @inlinable
    public var capacity: Int { Self.capacity }

    @inlinable
    public var count: Int {
        var total = 0
        for i in storage.indices {
            total &+= storage[i].nonzeroBitCount
        }
        return total
    }

    @inlinable
    public var isEmpty: Bool {
        for i in storage.indices where storage[i] != 0 {
            return false
        }
        return true
    }
}

extension Bitset.Static {

    @inlinable
    public func contains(_ member: Ordinal) -> Bool {
        contains(bit: Int(bitPattern: member))
    }

    @inlinable
    func contains(bit member: Int) -> Bool {
        word(Bitset.index(bit: member)) & Bitset.mask(bit: member) != 0
    }

    @inlinable
    func word(_ index: Int) -> UInt {
        index >= 0 && index < storage.count ? storage[index] : 0
    }

    @inlinable
    func merged(_ other: Self, _ combine: (UInt, UInt) -> UInt) -> Self {
        var result = self
        for index in result.storage.indices {
            result.storage[index] = combine(result.storage[index], other.storage[index])
        }
        return result
    }

    @inlinable
    mutating func update(word index: Int, _ change: (inout UInt) -> Void) -> Bool {
        guard index >= 0 && index < storage.count else { return false }
        change(&storage[index])
        return true
    }
}

extension Bitset.Static {

    @inlinable
    @discardableResult
    public mutating func insert(_ member: Ordinal) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try insert(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func insert(bit member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        guard member >= 0 else {
            throw .bounds(.init(bit: member, capacity: Self.capacity))
        }
        let mask = Bitset.mask(bit: member)
        var wasSet = false
        let isHeld = update(word: Bitset.index(bit: member)) { word in
            wasSet = word & mask != 0
            word |= mask
        }
        guard isHeld else { throw .overflow(.init()) }
        return !wasSet
    }

    @inlinable
    @discardableResult
    public mutating func remove(_ member: Ordinal) throws(Bitset.Static<wordCount>.Error) -> Bool {
        try remove(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func remove(bit member: Int) throws(Bitset.Static<wordCount>.Error) -> Bool {
        let mask = Bitset.mask(bit: member)
        var wasSet = false
        let isHeld = update(word: Bitset.index(bit: member)) { word in
            wasSet = word & mask != 0
            word &= ~mask
        }
        guard isHeld else { throw .bounds(.init(bit: member, capacity: Self.capacity)) }
        return wasSet
    }

    @inlinable
    public mutating func removeAll() {
        for i in storage.indices {
            storage[i] = 0
        }
    }
}

extension Bitset.Static {

    @inlinable
    public func forEach(_ body: (Ordinal) -> Void) {
        for wordIndex in storage.indices {
            var word = storage[wordIndex]
            while word != 0 {
                body(Bitset.ordinal(word: wordIndex, bit: word.trailingZeroBitCount))
                word &= word &- 1
            }
        }
    }
}

extension Bitset.Static: Swift::Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        !lhs.storage.indices.contains { lhs.word($0) != rhs.word($0) }
    }
}

extension Bitset.Static: Swift::Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        for i in storage.indices {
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
