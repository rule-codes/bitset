import Bitset
import Iterator
import Testing

enum `Bitset Iterator Tests` {}

extension `Bitset Iterator Tests` {
    @Suite
    struct `Bitset iterators conform to Institute iteration` {

        @Test
        func `bitset iterator satisfies Institute iteration`() throws {
            var bitset = Bitset()
            try bitset.insert(7)
            try bitset.insert(2)
            try bitset.insert(11)

            #expect(collect(bitset.makeIterator()) == [2, 7, 11])
        }

        private func collect<I: Iterator::Iterator.`Protocol`>(_ source: consuming I) -> [Ordinal]
        where I.Element == Ordinal, I.Failure == Never {
            var iterator = source
            var result: [Ordinal] = []
            while let element = iterator.next() {
                result.append(element)
            }
            return result
        }

        @Test
        func `starts at the first member at or after the position`() throws {
            let bitset = try Bitset([2, 63, 64, 130])
            for start in 0...140 {
                var iterator = bitset.makeIterator(from: Ordinal(UInt(start)))
                var found: [Ordinal] = []
                while let member = iterator.next() { found.append(member) }
                #expect(found == [2, 63, 64, 130].filter { $0 >= start }.map { Ordinal(UInt($0)) })
            }
        }
    }
}
