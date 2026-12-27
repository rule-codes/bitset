import Testing

@testable import Bitset

enum `Bitset Capacity Tests` {}

extension `Bitset Capacity Tests` {
    @Suite
    struct `Bitset capacities remain representable` {
        @Test(arguments: [
            0, 1, 63, 64, 65, 127, 128, 129, Int.max - 64, Int.max - 63, Int.max - 1, Int.max,
        ])
        func `storage rounding gives the smallest whole word extent containing every requested bit`(
            _ capacity: Int
        ) {
            let words = Bitset.storageWordCount(for: capacity)
            let coveredBits = UInt(words) * UInt(UInt.bitWidth)
            #expect(coveredBits >= UInt(capacity))
            #expect(coveredBits - UInt(capacity) < UInt(UInt.bitWidth))
            #expect(words == 0 || UInt(words - 1) * UInt(UInt.bitWidth) < UInt(capacity))
            #expect(UInt(words) * UInt(MemoryLayout<UInt>.stride) <= UInt(Int.max))
        }

        @Test
        func `a word count of no or fewer bits is zero and of others is the rounded quotient`() {
            #expect(Bitset.storageWordCount(for: -1) == 0)
            #expect(Bitset.storageWordCount(for: Int.min) == 0)
            var bits = Int.max
            while bits > 0 {
                #expect(Bitset.storageWordCount(for: bits) == bits / 64 + (bits % 64 == 0 ? 0 : 1))
                bits = bits / 5 * 3
            }
        }

        @Test
        func `the last bit of the last word is the largest position`() {
            let last = Int.max / UInt.bitWidth
            #expect(Bitset.ordinal(word: last, bit: 0) == Ordinal(UInt(last * UInt.bitWidth)))
            #expect(Bitset.ordinal(word: last, bit: UInt.bitWidth - 1) == Ordinal(UInt(Int.max)))
            #expect(Bitset.mask(word: last, from: 0, to: Int.max) == UInt.max >> 1)
            #expect(Bitset.mask(word: last, from: Int.max - 1, to: Int.max) == 1 << (UInt.bitWidth - 2))
            #expect(Bitset.mask(word: 0, from: Int.max, to: Int.max) == 0)
        }

        @Test
        func `an inline set of more words than positions exist has no capacity`() {
            #expect(Bitset.Static<0x0200_0000_0000_0000>.capacity == 0)
            #expect(Bitset.Static<3>.capacity == 192)
        }

        @Test
        func `static word capacities accept the largest representable product and reject overflow`() {
            let last = Int.max / UInt.bitWidth
            #expect(Bitset.bitCapacity(forWordCount: 0) == 0)
            #expect(Bitset.bitCapacity(forWordCount: last) == Int.max - Int.max % UInt.bitWidth)
            #expect(Bitset.bitCapacity(forWordCount: last + 1) == nil)
            #expect(Bitset.bitCapacity(forWordCount: Int.max) == nil)
            #expect(Bitset.bitCapacity(forWordCount: -1) == nil)
            #expect(Bitset.bitCapacity(forWordCount: Int.min) == nil)
        }

        @Test(arguments: [0, 1, 63, 64, 65, 127, 128, 129])
        func `allocated capacity excludes padding bits across word boundaries`(_ capacity: Int) throws {
            var dynamic = try Bitset(capacity: Cardinal(UInt(bitPattern: capacity)))
            var fixed = try Bitset.Fixed(capacity: Cardinal(UInt(bitPattern: capacity)))
            for member in 0..<capacity {
                try dynamic.insert(Ordinal(UInt(bitPattern: member)))
                try fixed.insert(Ordinal(UInt(bitPattern: member)))
            }
            #expect(dynamic.capacity == capacity)
            #expect(fixed.capacity == capacity)
            #expect(dynamic.count == capacity)
            #expect(fixed.count == capacity)
            let expected = (0..<capacity).map { Ordinal(UInt(bitPattern: $0)) }
            #expect(Array(dynamic) == expected)
            var fixedMembers: [Ordinal] = []
            fixed.forEach { fixedMembers.append($0) }
            #expect(fixedMembers == expected)
            #expect(!dynamic.contains(Ordinal(UInt(bitPattern: capacity))))
            #expect(!fixed.contains(Ordinal(UInt(bitPattern: capacity))))
            #expect(!dynamic.contains(Ordinal(UInt(bitPattern: Int.max))))
            #expect(!fixed.contains(Ordinal(UInt(bitPattern: Int.min))))
        }

        @Test
        func `failed dynamic mutations preserve both membership and capacity`() throws {
            var bitset = try Bitset([0, 63, 64])
            let original = bitset
            let capacity = bitset.capacity
            for member in [Int.min, -1, Int.max] {
                do throws(Bitset.Error) {
                    try bitset.insert(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected an unrepresentable member to fail")
                } catch {
                    #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: Cardinal(UInt(bitPattern: capacity)))))
                }
                #expect(bitset == original)
                #expect(bitset.capacity == capacity)
            }
            for member in [Int.min, -1, capacity, Int.max] {
                do throws(Bitset.Error) {
                    try bitset.remove(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected removal outside capacity to fail")
                } catch {
                    #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: Cardinal(UInt(bitPattern: capacity)))))
                }
                #expect(bitset == original)
                #expect(bitset.capacity == capacity)
            }
        }

        @Test
        func `fixed failures distinguish overflow from bounds without changing storage`() throws {
            var bitset = try Bitset.Fixed(capacity: Cardinal(65)) {
                0
                64
            }
            let original = bitset
            for member in [Int.min, -1, 65, Int.max] {
                do throws(Bitset.Fixed.Error) {
                    try bitset.insert(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected fixed insertion outside capacity to fail")
                } catch {
                    if member < 0 {
                        #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: 65)))
                    } else {
                        #expect(error == .overflow(.init()))
                    }
                }
                #expect(bitset == original)
                do throws(Bitset.Fixed.Error) {
                    try bitset.remove(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected fixed removal outside capacity to fail")
                } catch {
                    #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: 65)))
                }
                #expect(bitset == original)
            }
        }

        @Test
        func `static failures retain their specialization and leave membership unchanged`() throws {
            var bitset = try Bitset.Static<2> {
                0
                127
            }
            let original = bitset
            for member in [Int.min, -1, 128, Int.max] {
                do throws(Bitset.Static<2>.Error) {
                    try bitset.insert(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected static insertion outside capacity to fail")
                } catch {
                    if member < 0 {
                        #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: 128)))
                    } else {
                        #expect(error == .overflow(.init()))
                    }
                }
                #expect(bitset == original)
                do throws(Bitset.Static<2>.Error) {
                    try bitset.remove(Ordinal(UInt(bitPattern: member)))
                    Issue.record("Expected static removal outside capacity to fail")
                } catch {
                    #expect(error == .bounds(.init(member: Ordinal(UInt(bitPattern: member)), capacity: 128)))
                }
                #expect(bitset == original)
            }
        }

        @Test
        func `constructors and builders throw errors in their owning domains`() {
            #expect(throws: Bitset.Error.invalidCapacity(.init())) {
                _ = try Bitset(capacity: Cardinal(UInt(bitPattern: Int.min)))
            }
            #expect(throws: Bitset.Fixed.Error.invalidCapacity(.init())) {
                _ = try Bitset.Fixed(capacity: Cardinal(UInt(bitPattern: -1)))
            }
            #expect(throws: Bitset.Error.bounds(.init(member: Ordinal(UInt(bitPattern: Int.max)), capacity: 2))) {
                _ = try Bitset {
                    1
                    Int.max
                }
            }
            #expect(throws: Bitset.Error.bounds(.init(member: Ordinal(UInt(bitPattern: -1)), capacity: 2))) {
                _ = try Bitset([1, -1])
            }
            #expect(throws: Bitset.Fixed.Error.overflow(.init())) {
                _ = try Bitset.Fixed(capacity: Cardinal(2)) {
                    1
                    2
                }
            }
            #expect(throws: Bitset.Static<1>.Error.overflow(.init())) {
                _ = try Bitset.Static<1> {
                    1
                    64
                }
            }
            let dynamic: any Swift.Error = Bitset.Error.bounds(.init(member: Ordinal(UInt(bitPattern: 1)), capacity: Cardinal(UInt(bitPattern: 0))))
            let fixed: any Swift.Error = Bitset.Fixed.Error.bounds(.init(member: Ordinal(UInt(bitPattern: 1)), capacity: Cardinal(UInt(bitPattern: 0))))
            let singleWord: any Swift.Error = Bitset.Static<1>.Error.overflow(.init())
            #expect(!(dynamic is Bitset.Fixed.Error))
            #expect(!(fixed is Bitset.Error))
            #expect(!(singleWord is Bitset.Static<2>.Error))
        }

        @Test
        func `zero word static sets are empty and reject insertion with overflow`() {
            var bitset = Bitset.Static<0>()
            #expect(bitset.capacity == 0)
            #expect(bitset.isEmpty)
            #expect(bitset.count == 0)
            #expect(!bitset.contains(0))
            #expect(throws: Bitset.Static<0>.Error.overflow(.init())) {
                try bitset.insert(0)
            }
            #expect(bitset.isEmpty)
        }

        @Test
        func `exhausted iterators keep returning no member`() throws {
            var empty = Bitset().makeIterator()
            for _ in 0..<100 { #expect(empty.next() == nil) }
            var iterator = try Bitset([0, 64]).makeIterator()
            #expect(iterator.next() == 0)
            #expect(iterator.next() == 64)
            #expect(iterator.next() == nil)
            for _ in 0..<100 { #expect(iterator.next() == nil) }
        }
    }
}
