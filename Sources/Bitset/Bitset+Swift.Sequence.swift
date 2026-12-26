public import Iterator
public import Ordinal

extension Bitset: Swift::Sequence {

    public struct Iterator: Iterator::Iterator.`Protocol`, IteratorProtocol, Sendable {
        @usableFromInline
        let storage: ContiguousArray<UInt>

        @usableFromInline
        let capacity: Int

        @usableFromInline
        var wordIndex: Int

        @usableFromInline
        var currentWord: UInt

        @usableFromInline
        init(storage: ContiguousArray<UInt>, capacity: Int) {
            self.storage = storage
            self.capacity = capacity
            self.wordIndex = 0
            self.currentWord = storage.isEmpty ? 0 : storage[0]
        }

        @usableFromInline
        init(storage: ContiguousArray<UInt>, capacity: Int, from start: Int) {
            self.storage = storage
            self.capacity = capacity
            self.wordIndex = Swift.min(start / UInt.bitWidth, storage.count)
            self.currentWord = wordIndex < storage.count ? storage[wordIndex] & ~Bitset.low(start % UInt.bitWidth) : 0
        }
    }

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(storage: storage, capacity: capacity)
    }

    @inlinable
    public func makeIterator(from start: Ordinal) -> Iterator {
        Iterator(storage: storage, capacity: capacity, from: Self.position(start))
    }
}

extension Bitset.Iterator: Swift.Equatable {}
extension Bitset.Iterator: Swift.Hashable {}
