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
        let wordCount = Self.storageWordCount(for: capacity)
        self.storage = ContiguousArray(repeating: 0, count: wordCount)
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
        precondition(capacity >= 0)
        return capacity / bitsPerWord + (capacity % bitsPerWord == 0 ? 0 : 1)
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
            total += word.nonzeroBitCount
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
        guard member >= 0 && member < capacity else { return false }
        let wordIndex = member / Self.bitsPerWord
        let bitIndex = member % Self.bitsPerWord
        let mask: UInt = 1 << bitIndex
        return (storage[wordIndex] & mask) != 0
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
            grow(toInclude: member)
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
    public mutating func remove(_ member: Ordinal) throws(Bitset.Error) -> Bool {
        try remove(bit: Int(bitPattern: member))
    }

    @usableFromInline
    @discardableResult
    mutating func remove(bit member: Int) throws(Bitset.Error) -> Bool {
        guard member >= 0 && member < capacity else {
            throw .bounds(.init(bit: member, capacity: capacity))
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
        for i in storage.indices {
            storage[i] = 0
        }
    }

    @usableFromInline
    mutating func grow(toInclude member: Int) {
        let newCapacity = member + 1
        let newWordCount = Self.storageWordCount(for: newCapacity)
        let oldWordCount = storage.count

        if newWordCount > oldWordCount {
            storage.append(contentsOf: repeatElement(0, count: newWordCount - oldWordCount))
        }
        storedCapacity = newCapacity
    }
}

extension Bitset {

    @inlinable
    public var min: Ordinal? {
        for wordIndex in storage.indices {
            let word = storage[wordIndex]
            if word != 0 {
                let lowestBit = word.trailingZeroBitCount
                let element = wordIndex * Self.bitsPerWord + lowestBit
                return element < capacity ? Ordinal(UInt(bitPattern: element)) : nil
            }
        }
        return nil
    }

    @inlinable
    public var max: Ordinal? {
        for wordIndex in storage.indices.reversed() {
            let word = storage[wordIndex]
            if word != 0 {
                let highestBit = UInt.bitWidth - 1 - word.leadingZeroBitCount
                let element = wordIndex * Self.bitsPerWord + highestBit
                return element < capacity ? Ordinal(UInt(bitPattern: element)) : nil
            }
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
                let bitIndex = word.trailingZeroBitCount
                let globalIndex = wordIndex * Self.bitsPerWord + bitIndex
                if globalIndex < capacity {
                    body(Ordinal(UInt(bitPattern: globalIndex)))
                }
                word &= word - 1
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
        var significant = storage.count
        while significant > 0 && storage[significant - 1] == 0 {
            significant -= 1
        }
        storage.prefix(significant).forEach { word in
            hasher.combine(word)
        }
    }
}

extension Bitset {

    @inlinable
    public mutating func formUnion(_ other: Bitset) {
        extend(toWordCount: other.storage.count, capacity: other.storedCapacity)
        for index in other.storage.indices {
            storage[index] |= other.storage[index]
        }
    }

    @inlinable
    public mutating func formIntersection(_ other: Bitset) {
        for index in storage.indices {
            storage[index] &= other.word(at: Ordinal(UInt(index)))
        }
    }

    @inlinable
    public mutating func subtract(_ other: Bitset) {
        for index in 0..<Swift.min(storage.count, other.storage.count) {
            storage[index] &= ~other.storage[index]
        }
    }

    @inlinable
    public mutating func formSymmetricDifference(_ other: Bitset) {
        extend(toWordCount: other.storage.count, capacity: other.storedCapacity)
        for index in other.storage.indices {
            storage[index] ^= other.storage[index]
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
        self.init(__storage: storage, capacity: storage.count * UInt.bitWidth)
    }

    @inlinable
    public var occupiedWordCount: Int {
        var count = storage.count
        while count > 0 && storage[count - 1] == 0 {
            count -= 1
        }
        return count
    }

    @inlinable
    public var words: Swift::ArraySlice<UInt> {
        storage[..<occupiedWordCount]
    }

    @inlinable
    public func word(at index: Ordinal) -> UInt {
        let position = Self.position(index)
        return position < storage.count ? storage[position] : 0
    }

    @inlinable
    public mutating func compact() {
        let count = occupiedWordCount
        guard count < storage.count else { return }
        storage.removeLast(storage.count - count)
        storedCapacity = Swift.min(storedCapacity, count * UInt.bitWidth)
    }

    @inlinable
    public mutating func reserve(minimum: Cardinal) {
        storage.reserveCapacity(Self.storageWordCount(for: Int(bitPattern: minimum)))
    }
}
