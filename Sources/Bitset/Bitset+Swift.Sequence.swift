public import Iterator
public import Ordinal

extension Bitset: Swift::Sequence {

    public struct Iterator: Iterator::Iterator.`Protocol`, IteratorProtocol, Sendable {
        @usableFromInline
        let members: Bitset

        @usableFromInline
        var wordIndex: Int

        @usableFromInline
        var currentWord: UInt

        @usableFromInline
        init(_ members: Bitset, from start: Int) {
            self.members = members
            self.wordIndex = start / UInt.bitWidth
            self.currentWord = (members.word(wordIndex) ?? 0) & ~Bitset.low(start % UInt.bitWidth)
        }
    }

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(self, from: 0)
    }

    @inlinable
    public func makeIterator(from start: Ordinal) -> Iterator {
        Iterator(self, from: Self.position(start))
    }
}

extension Bitset.Iterator: Swift.Equatable {}
extension Bitset.Iterator: Swift.Hashable {}
