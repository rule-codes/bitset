public import Cardinal
public import Ordinal

public struct Bitset: Sendable {
    @usableFromInline
    var storage: ContiguousArray<UInt>

    @usableFromInline
    var storedCapacity: Int

    @inlinable
    public init() {
        self.storage = []
        self.storedCapacity = 0
    }

    @inlinable
    public init(capacity: Cardinal) throws(Bitset.Error) {
        try self.init(bits: Int(bitPattern: capacity))
    }

    @usableFromInline
    init(bits capacity: Int) throws(Bitset.Error) {
        guard capacity >= 0 else {
            throw .invalidCapacity(.init())
        }
        self.init(zeroed: capacity)
    }

    @usableFromInline
    init(zeroed capacity: Int) {
        self.storage = ContiguousArray(repeating: 0, count: Swift.max(0, Self.storageWordCount(for: capacity)))
        self.storedCapacity = capacity
    }

    @usableFromInline
    init(__storage: ContiguousArray<UInt>, capacity: Int) {
        self.storage = __storage
        self.storedCapacity = capacity
    }
}

extension Bitset {

    @inlinable
    public static var bitsPerWord: Int { UInt.bitWidth }

    @usableFromInline
    static func storageWordCount(for capacity: Int) -> Int {
        let bits = UInt(clamping: capacity)
        let width = UInt(UInt.bitWidth)
        return Int(bitPattern: bits / width &+ (bits % width == 0 ? 0 : 1))
    }

    @usableFromInline
    static func bitCapacity(forWordCount wordCount: Int) -> Int? {
        guard wordCount >= 0 else { return nil }
        let (capacity, overflow) = wordCount.multipliedReportingOverflow(by: bitsPerWord)
        return overflow ? nil : capacity
    }
}

extension Bitset {

    @inlinable
    public var capacity: Int { storedCapacity }

    @inlinable
    public var count: Int {
        var total = 0
        for word in storage {
            total &+= word.nonzeroBitCount
        }
        return total
    }

    @inlinable
    public var isEmpty: Bool {
        for word in storage {
            if word != 0 { return false }
        }
        return true
    }
}

extension Bitset {

    @inlinable
    public func contains(_ member: Ordinal) -> Bool {
        contains(bit: Int(bitPattern: member))
    }

    @inlinable
    func contains(bit member: Int) -> Bool {
        guard let word = word(Self.index(bit: member)) else { return false }
        return word & Self.mask(bit: member) != 0
    }
}

extension Bitset {

    @inlinable
    func word(_ index: Int) -> UInt? {
        index >= 0 && index < storage.count ? storage[index] : nil
    }

    @inlinable
    @discardableResult
    mutating func update(word index: Int, _ change: (inout UInt) -> Void) -> Bool {
        guard index >= 0 && index < storage.count else { return false }
        change(&storage[index])
        return true
    }

    @inlinable
    mutating func set(bit member: Int) -> Bool {
        let mask = Self.mask(bit: member)
        var wasSet = false
        update(word: Self.index(bit: member)) { word in
            wasSet = word & mask != 0
            word |= mask
        }
        return !wasSet
    }

    @inlinable
    mutating func unset(bit member: Int) -> Bool {
        let mask = Self.mask(bit: member)
        var wasSet = false
        update(word: Self.index(bit: member)) { word in
            wasSet = word & mask != 0
            word &= ~mask
        }
        return wasSet
    }

    @inlinable
    static func index(bit member: Int) -> Int {
        let word = UInt(truncatingIfNeeded: member) / UInt(UInt.bitWidth)
        return Int(bitPattern: word)
    }

    @inlinable
    static func mask(bit member: Int) -> UInt {
        1 &<< (member % bitsPerWord)
    }
}

extension Bitset {

    @inlinable
    @discardableResult
    public mutating func insert(_ member: Ordinal) throws(Bitset.Error) -> Bool {
        try insert(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func insert(bit member: Int) throws(Bitset.Error) -> Bool {
        guard member >= 0 && member < Int.max else {
            throw .bounds(.init(bit: member, capacity: capacity))
        }

        if member >= capacity {
            let newCapacity = member + 1
            extend(toWordCount: Self.storageWordCount(for: newCapacity), capacity: newCapacity)
        }

        return set(bit: member)
    }

    @inlinable
    @discardableResult
    public mutating func remove(_ member: Ordinal) throws(Bitset.Error) -> Bool {
        try remove(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func remove(bit member: Int) throws(Bitset.Error) -> Bool {
        guard member >= 0 && member < capacity else {
            throw .bounds(.init(bit: member, capacity: capacity))
        }
        return unset(bit: member)
    }

    @inlinable
    public mutating func removeAll() {
        for i in storage.indices {
            storage[i] = 0
        }
    }
}

extension Bitset {

    @inlinable
    public var min: Ordinal? {
        first(from: .zero)
    }

    @inlinable
    public var max: Ordinal? {
        var index = storage.count &- 1
        while let word = word(index) {
            if word != 0 {
                return Self.ordinal(word: index, bit: UInt.bitWidth &- 1 &- word.leadingZeroBitCount)
            }
            index &-= 1
        }
        return nil
    }

    @inlinable
    public mutating func clear() {
        removeAll()
    }
}

extension Bitset {

    @inlinable
    public init<S: Swift::Sequence>(_ members: S) throws(Bitset.Error) where S.Element == Int {
        self.init()
        for member in members {
            try insert(bit: member)
        }
    }
}

extension Bitset {

    @inlinable
    public func forEach(_ body: (Ordinal) -> Void) {
        for (wordIndex, var word) in storage.enumerated() {
            while word != 0 {
                body(Self.ordinal(word: wordIndex, bit: word.trailingZeroBitCount))
                word &= word &- 1
            }
        }
    }
}

extension Bitset: Swift::CustomStringConvertible {

    public var description: String {
        let elements = Array(self.prefix(10))
        let suffix = count > 10 ? ", ..." : ""
        return "Bitset({\(elements.map(String.init).joined(separator: ", "))\(suffix)})"
    }
}

extension Bitset: Swift::Equatable {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        let common = Swift::min(lhs.storage.count, rhs.storage.count)
        return !zip(lhs.storage, rhs.storage).contains(where: { $0.0 != $0.1 })
            && !lhs.storage.dropFirst(common).contains(where: { $0 != 0 })
            && !rhs.storage.dropFirst(common).contains(where: { $0 != 0 })
    }
}

extension Bitset: Swift::Hashable {

    @inlinable
    public func hash(into hasher: inout Hasher) {
        let count = occupiedWordCount
        for index in storage.indices {
            guard index < count else { return }
            hasher.combine(storage[index])
        }
    }
}

extension Bitset {

    @inlinable
    public mutating func formUnion(_ other: Bitset) {
        guard !other.storage.isEmpty else { return }
        extend(toWordCount: other.storage.count, capacity: other.storedCapacity)
        let source = other.storage.span
        var words = storage.mutableSpan
        for index in words.indices {
            guard index < source.count else { return }
            words[index] |= source[index]
        }
    }

    @inlinable
    public mutating func formIntersection(_ other: Bitset) {
        for index in other.storage.indices {
            guard index < storage.count else { return }
            storage[index] &= other.storage[index]
        }
        var index = other.storage.count
        while update(word: index, { $0 = 0 }) {
            index &+= 1
        }
    }

    @inlinable
    public mutating func subtract(_ other: Bitset) {
        for index in other.storage.indices {
            guard index < storage.count else { return }
            storage[index] &= ~other.storage[index]
        }
    }

    @inlinable
    public mutating func formSymmetricDifference(_ other: Bitset) {
        guard !other.storage.isEmpty else { return }
        extend(toWordCount: other.storage.count, capacity: other.storedCapacity)
        let source = other.storage.span
        var words = storage.mutableSpan
        for index in words.indices {
            guard index < source.count else { return }
            words[index] ^= source[index]
        }
    }

    @usableFromInline
    mutating func extend(toWordCount count: Int, capacity: Int) {
        if count > storage.count {
            storage.append(contentsOf: repeatElement(0, count: count - storage.count))
        }
        storedCapacity = Swift.max(storedCapacity, capacity)
    }
}

extension Bitset {

    @inlinable
    public init(words: some Swift.Sequence<UInt>) {
        let storage = ContiguousArray(words)
        self.init(__storage: storage, capacity: storage.count &* UInt.bitWidth)
    }

    @inlinable
    public var occupiedWordCount: Int {
        var index = storage.count &- 1
        while let word = word(index) {
            if word != 0 { return index &+ 1 }
            index &-= 1
        }
        return 0
    }

    @inlinable
    public var words: Swift::ArraySlice<UInt> {
        guard let last = storage.lastIndex(where: { $0 != 0 }) else { return [] }
        return storage[...last]
    }

    @inlinable
    public func word(at index: Ordinal) -> UInt {
        word(Self.position(index)) ?? 0
    }

    @inlinable
    public mutating func compact() {
        storage.removeLast(storage.count &- occupiedWordCount)
        storedCapacity = Swift.min(storedCapacity, storage.count &* UInt.bitWidth)
    }

    @inlinable
    public mutating func reserve(minimum: Cardinal) {
        storage.reserveCapacity(Self.storageWordCount(for: Self.position(Ordinal(minimum))))
    }
}
