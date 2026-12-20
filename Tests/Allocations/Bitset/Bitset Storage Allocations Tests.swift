#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bitset
    import Cardinal
    import Testing

    extension Allocations {
        static let members: [Int] = [1, 2, 3]
        static let capacity: Cardinal = 64

        @Test
        func `a bitset of a capacity keeps its words in one array`() {
            Self.record("Bitset.init(capacity:)", expected: 1) {
                do throws(Bitset.Error) {
                    Benchmark.consume(try Bitset(capacity: Self.capacity))
                } catch {}
            }
        }

        @Test
        func `a bitset of members keeps its words in one array`() {
            Self.record("Bitset.init(_:)", expected: 1) {
                do throws(Bitset.Error) {
                    Benchmark.consume(try Bitset(Self.members))
                } catch {}
            }
        }

        @Test
        func `a fixed bitset keeps its words in one array`() {
            Self.record("Bitset.Fixed.init(capacity:)", expected: 1) {
                do throws(Bitset.Fixed.Error) {
                    Benchmark.consume(try Bitset.Fixed(capacity: Self.capacity))
                } catch {}
            }
        }

        @Test
        func `a fixed bitset of built members keeps its words in one array`() {
            Self.record("Bitset.Fixed.init(capacity:_:)", expected: 1) {
                do throws(Bitset.Fixed.Error) {
                    Benchmark.consume(try Bitset.Fixed(capacity: Self.capacity, { Self.members }))
                } catch {}
            }
        }

        @Test
        func `a bitset of a sequence keeps its words in one array`() {
            Self.record("Bitset.init(_: S)", expected: 1) {
                do throws(Bitset.Error) {
                    Benchmark.consume(try Bitset(Self.members))
                } catch {}
            }
        }

        @Test
        func `a bitset of a builder keeps its words in one array`() {
            Self.record("Bitset.init(_: () -> [Int])", expected: 1) {
                do throws(Bitset.Error) {
                    Benchmark.consume(try Bitset({ Self.members }))
                } catch {}
            }
        }
    }
#endif
