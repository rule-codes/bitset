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
    }
}
