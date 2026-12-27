import Bitset
import Testing

@Suite
struct `Bitset Word Operation Tests` {

    struct Generator: RandomNumberGenerator {
        var state: UInt64

        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var value = state
            value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
            value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
            return value ^ (value >> 31)
        }
    }

    static let limits = [0, 1, 63, 64, 65, 127, 128, 129, 300]

    static func random(below limit: Int, _ generator: inout Generator) throws -> (Bitset, Set<Int>) {
        let model = Set((0..<limit).filter { _ in Bool.random(using: &generator) })
        return (try Bitset(model.sorted()), model)
    }

    static func members(_ set: Bitset) -> [Int] {
        set.map { Int(bitPattern: $0) }
    }

    static func ordinal(_ value: Int) -> Ordinal {
        Ordinal(UInt(value))
    }

    @Test(arguments: limits, limits)
    func `forming with a set matches the model`(_ first: Int, _ second: Int) throws {
        var generator = Generator(state: UInt64(first * 1000 + second))
        let (a, x) = try Self.random(below: first, &generator)
        let (b, y) = try Self.random(below: second, &generator)

        var union = a
        union.formUnion(b)
        #expect(Self.members(union) == x.union(y).sorted())

        var intersection = a
        intersection.formIntersection(b)
        #expect(Self.members(intersection) == x.intersection(y).sorted())

        var difference = a
        difference.subtract(b)
        #expect(Self.members(difference) == x.subtracting(y).sorted())

        var symmetric = a
        symmetric.formSymmetricDifference(b)
        #expect(Self.members(symmetric) == x.symmetricDifference(y).sorted())
    }

    @Test(arguments: limits)
    func `forming with a range matches the model`(_ limit: Int) throws {
        var generator = Generator(state: UInt64(limit))
        for _ in 0..<60 {
            let (a, x) = try Self.random(below: limit, &generator)
            let lower = Int.random(in: 0...320, using: &generator)
            let upper = Int.random(in: lower...320, using: &generator)
            let range = Self.ordinal(lower)..<Self.ordinal(upper)
            let y = Set(lower..<upper)

            var union = a
            union.formUnion(range)
            #expect(Self.members(union) == x.union(y).sorted())

            var intersection = a
            intersection.formIntersection(range)
            #expect(Self.members(intersection) == x.intersection(y).sorted())

            var difference = a
            difference.subtract(range)
            #expect(Self.members(difference) == x.subtracting(y).sorted())

            var symmetric = a
            symmetric.formSymmetricDifference(range)
            #expect(Self.members(symmetric) == x.symmetricDifference(y).sorted())

            #expect(a.count(in: range) == Cardinal(UInt(x.intersection(y).count)))
        }
    }

    @Test(arguments: limits)
    func `positions match the sorted members`(_ limit: Int) throws {
        var generator = Generator(state: UInt64(limit &+ 7))
        let (set, model) = try Self.random(below: limit, &generator)
        let sorted = model.sorted()
        for position in 0...(limit + 70) {
            let below = sorted.prefix { $0 < position }.count
            for offset in [-66, -2, -1, 0, 1, 66] {
                let index = below + offset
                let expected = sorted.indices.contains(index) ? Self.ordinal(sorted[index]) : nil
                #expect(set.member(offset: Difference(exactly: offset), from: Self.ordinal(position)) == expected)
            }
            #expect(set.first(from: Self.ordinal(position)) == sorted.first { $0 >= position }.map(Self.ordinal))
            #expect(set.last(before: Self.ordinal(position)) == sorted.last { $0 < position }.map(Self.ordinal))
        }
    }

    @Test
    func `words give the members and compacting drops the empty tail`() throws {
        var set = Bitset(words: [0b101, 0, 1, 0, 0])
        #expect(Self.members(set) == [0, 2, 128])
        #expect(set.words.count == 3)
        #expect(set.word(at: 0) == 0b101)
        #expect(set.word(at: 9) == 0)
        set.compact()
        #expect(set.words.count == 3)
        #expect(set.capacity == 192)
        set.reserve(minimum: Cardinal(UInt(1000)))
        #expect(Self.members(set) == [0, 2, 128])
    }

    @Test
    func `a set without members has no words`() throws {
        var set = Bitset()
        #expect(set.words.isEmpty)
        try set.insert(100)
        #expect(set.words.count == 2)
        try set.remove(100)
        #expect(set.words.isEmpty)
    }

    @Test
    func `an empty range changes neither members nor capacity`() throws {
        let original = try Bitset([3])
        var set = original
        set.formUnion(Ordinal(100)..<Ordinal(100))
        #expect(set == original)
        #expect(set.capacity == original.capacity)
        set.formSymmetricDifference(Ordinal(100)..<Ordinal(100))
        #expect(set == original)
        #expect(set.capacity == original.capacity)
    }

    @Test
    func `compacting a set without an empty tail keeps its capacity`() throws {
        var set = try Bitset([1, 70])
        set.compact()
        #expect(Self.members(set) == [1, 70])
        #expect(set.capacity == 71)
        try set.remove(70)
        set.compact()
        #expect(set.capacity == 64)
        #expect(throws: Bitset.Error.self) { try set.remove(70) }
    }

    @Test
    func `an offset past every position finds no member`() throws {
        let set = try Bitset([1, 70])
        let far = Difference.positive(Difference.Magnitude(Cardinal(UInt.max)))
        #expect(set.member(offset: far, from: 0) == nil)
        #expect(set.member(offset: Difference(exactly: Int.max), from: 0) == nil)
        #expect(set.member(offset: Difference(exactly: Int.min), from: Ordinal(UInt.max)) == nil)
        #expect(set.first(from: Ordinal(UInt.max)) == nil)
        #expect(set.last(before: Ordinal(UInt.max)) == 70)
    }

    @Test(arguments: [(members: [], words: 0), (members: [63], words: 1), (members: [64], words: 2), (members: [1, 200], words: 4)])
    func `the occupied word count ends at the last word with a member`(_ row: (members: [Int], words: Int)) throws {
        var set = try Bitset(row.members)
        #expect(set.occupiedWordCount == row.words)
        try set.insert(Ordinal(500))
        try set.remove(Ordinal(500))
        #expect(set.occupiedWordCount == row.words)
    }
}
