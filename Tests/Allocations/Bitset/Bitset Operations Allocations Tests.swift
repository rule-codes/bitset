#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bitset
    import Cardinal
    import Ordinal
    import Testing

    extension Allocations {
        static let member: Ordinal = Ordinal(UInt(3))

        static func bitset() -> Bitset {
            do throws(Bitset.Error) {
                var value = Bitset()
                _ = try value.insert(Self.member)
                return value
            } catch {
                preconditionFailure("a bitset takes the member 3: \(error)")
            }
        }

        static func fixed() -> Bitset.Fixed {
            do throws(Bitset.Fixed.Error) {
                var value = try Bitset.Fixed(capacity: Self.capacity)
                _ = try value.insert(Self.member)
                return value
            } catch {
                preconditionFailure("a fixed bitset of 64 takes the member 3: \(error)")
            }
        }

        static func inline() -> Bitset.Static<1> {
            do throws(Bitset.Static<1>.Error) {
                var value = Bitset.Static<1>()
                _ = try value.insert(Self.member)
                return value
            } catch {
                preconditionFailure("an inline bitset of one word takes the member 3: \(error)")
            }
        }

        @Test
        func `a bitset algebra of another bitset allocates for its result only`() {
            let a = Self.bitset()
            let b = Self.bitset()
            Self.record("Bitset.Algebra.union(_:)", expected: 1) {
                Benchmark.consume(a.algebra.union(b))
            }
            Self.record("Bitset.Algebra.intersection(_:)", expected: 1) {
                Benchmark.consume(a.algebra.intersection(b))
            }
            Self.record("Bitset.Algebra.subtract(_:)", expected: 1) {
                Benchmark.consume(a.algebra.subtract(b))
            }
            Self.record("Bitset.Algebra.symmetric", expected: 0) {
                Benchmark.consume(a.algebra.symmetric)
            }
            Self.record("Bitset.Algebra.Symmetric.difference(_:)", expected: 1) {
                Benchmark.consume(a.algebra.symmetric.difference(b))
            }
        }

        @Test
        func `a fixed bitset reads and writes without allocating`() {
            var a = Self.fixed()
            let b = Self.fixed()
            Self.record("Bitset.Fixed.==(_:_:)", expected: 0) {
                Benchmark.consume(a == b)
            }
            Self.record("Bitset.Fixed.hash(into:)", expected: 0) {
                var hasher = Hasher()
                a.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Bitset.Fixed.count", expected: 0) {
                Benchmark.consume(a.count)
            }
            Self.record("Bitset.Fixed.isEmpty", expected: 0) {
                Benchmark.consume(a.isEmpty)
            }
            Self.record("Bitset.Fixed.contains(_:)", expected: 0) {
                Benchmark.consume(a.contains(Self.member))
            }
            Self.record("Bitset.Fixed.insert(_:)", expected: 0) {
                do throws(Bitset.Fixed.Error) {
                    Benchmark.consume(try a.insert(Self.member))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("Bitset.Fixed.remove(_:)", expected: 0) {
                do throws(Bitset.Fixed.Error) {
                    Benchmark.consume(try a.remove(Self.member))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("Bitset.Fixed.removeAll()", expected: 0) {
                a.removeAll()
            }
            Self.record("Bitset.Fixed.forEach(_:)", expected: 0) {
                a.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `a fixed bitset algebra and relation allocate for results only`() {
            var a = Self.fixed()
            let b = Self.fixed()
            Self.record("Bitset.Fixed.algebra", expected: 1) {
                Benchmark.consume(a.algebra)
            }
            Self.record("Bitset.Fixed.Algebra.union(_:)", expected: 1) {
                Benchmark.consume(a.algebra.union(b))
            }
            Self.record("Bitset.Fixed.Algebra.intersection(_:)", expected: 1) {
                Benchmark.consume(a.algebra.intersection(b))
            }
            Self.record("Bitset.Fixed.Algebra.subtract(_:)", expected: 1) {
                Benchmark.consume(a.algebra.subtract(b))
            }
            Self.record("Bitset.Fixed.Algebra.symmetric", expected: 1) {
                Benchmark.consume(a.algebra.symmetric)
            }
            Self.record("Bitset.Fixed.Algebra.Symmetric.difference(_:)", expected: 1) {
                Benchmark.consume(a.algebra.symmetric.difference(b))
            }
            Self.record("Bitset.Fixed.form(_:)", expected: 1) {
                a.form { $0.union(b) }
            }
            Self.record("Bitset.Fixed.relation", expected: 1) {
                Benchmark.consume(a.relation)
            }
            Self.record("Bitset.Fixed.Relation.isSubset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSubset(of: b))
            }
            Self.record("Bitset.Fixed.Relation.isSuperset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSuperset(of: b))
            }
            Self.record("Bitset.Fixed.Relation.isDisjoint(with:)", expected: 0) {
                Benchmark.consume(a.relation.isDisjoint(with: b))
            }
        }

        @Test
        func `a bitset relation and iterator allocate for nothing`() {
            let a = Self.bitset()
            let b = Self.bitset()
            Self.record("Bitset.Relation.isSubset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSubset(of: b))
            }
            Self.record("Bitset.Relation.isSuperset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSuperset(of: b))
            }
            Self.record("Bitset.Relation.isDisjoint(with:)", expected: 0) {
                Benchmark.consume(a.relation.isDisjoint(with: b))
            }
            Self.record("Bitset.Iterator.next()", expected: 0) {
                var iterator = a.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `an inline bitset never allocates`() {
            var a = Self.inline()
            let b = Self.inline()
            Self.record("Bitset.Static.init()", expected: 0) {
                Benchmark.consume(Bitset.Static<1>())
            }
            Self.record("Bitset.Static.init(_:)", expected: 0) {
                do throws(Bitset.Static<1>.Error) {
                    Benchmark.consume(try Bitset.Static<1>({ Self.members }))
                } catch {}
            }
            Self.record("Bitset.Static.==(_:_:)", expected: 0) {
                Benchmark.consume(a == b)
            }
            Self.record("Bitset.Static.hash(into:)", expected: 0) {
                var hasher = Hasher()
                a.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
            Self.record("Bitset.Static.capacity", expected: 0) {
                Benchmark.consume(Bitset.Static<1>.capacity)
            }
            Self.record("Bitset.Static.count", expected: 0) {
                Benchmark.consume(a.count)
            }
            Self.record("Bitset.Static.isEmpty", expected: 0) {
                Benchmark.consume(a.isEmpty)
            }
            Self.record("Bitset.Static.contains(_:)", expected: 0) {
                Benchmark.consume(a.contains(Self.member))
            }
            Self.record("Bitset.Static.insert(_:)", expected: 0) {
                do throws(Bitset.Static<1>.Error) {
                    Benchmark.consume(try a.insert(Self.member))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("Bitset.Static.remove(_:)", expected: 0) {
                do throws(Bitset.Static<1>.Error) {
                    Benchmark.consume(try a.remove(Self.member))
                } catch {
                    Issue.record(error)
                }
            }
            Self.record("Bitset.Static.removeAll()", expected: 0) {
                a.removeAll()
            }
            Self.record("Bitset.Static.forEach(_:)", expected: 0) {
                a.forEach { Benchmark.consume($0) }
            }
            Self.record("Bitset.Static.algebra", expected: 0) {
                Benchmark.consume(a.algebra)
            }
            Self.record("Bitset.Static.Algebra.union(_:)", expected: 0) {
                Benchmark.consume(a.algebra.union(b))
            }
            Self.record("Bitset.Static.Algebra.intersection(_:)", expected: 0) {
                Benchmark.consume(a.algebra.intersection(b))
            }
            Self.record("Bitset.Static.Algebra.subtract(_:)", expected: 0) {
                Benchmark.consume(a.algebra.subtract(b))
            }
            Self.record("Bitset.Static.Algebra.symmetric", expected: 0) {
                Benchmark.consume(a.algebra.symmetric)
            }
            Self.record("Bitset.Static.Algebra.Symmetric.difference(_:)", expected: 0) {
                Benchmark.consume(a.algebra.symmetric.difference(b))
            }
            Self.record("Bitset.Static.form(_:)", expected: 0) {
                a.form { $0.union(b) }
            }
            Self.record("Bitset.Static.relation", expected: 0) {
                Benchmark.consume(a.relation)
            }
            Self.record("Bitset.Static.Relation.isSubset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSubset(of: b))
            }
            Self.record("Bitset.Static.Relation.isSuperset(of:)", expected: 0) {
                Benchmark.consume(a.relation.isSuperset(of: b))
            }
            Self.record("Bitset.Static.Relation.isDisjoint(with:)", expected: 0) {
                Benchmark.consume(a.relation.isDisjoint(with: b))
            }
        }

        @Test
        func `an error value never allocates`() {
            Self.record("Bitset.Static.Error.Bounds.init(member:capacity:)", expected: 0) {
                Benchmark.consume(Bitset.Static<1>.Error.Bounds(member: Self.member, capacity: Self.capacity))
            }
            Self.record("Bitset.Static.Error.Overflow.init()", expected: 0) {
                Benchmark.consume(Bitset.Static<1>.Error.Overflow())
            }
        }
    }
#endif
