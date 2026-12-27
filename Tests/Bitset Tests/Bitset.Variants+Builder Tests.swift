import Testing

@testable import Bitset

enum `Bitset.Variants+Builder Tests` {}

extension `Bitset.Variants+Builder Tests` {
    @Suite struct `Static bitset builders preserve members within their capacity` {
    }
}

extension `Bitset.Variants+Builder Tests`.`Static bitset builders preserve members within their capacity` {
    @Suite struct `Static builders construct sets from bounded member expressions` {
        @Test
        func `static builders retain members within their capacity`() throws {
            let b = try Bitset.Static<2> {
                1
                5
                10
            }
            #expect(b.contains(5))
            #expect(b.count == 3)
            #expect(!b.isEmpty)
        }
    }

    @Suite struct `Static sets update in place and hash by membership` {
        @Test
        func `forming an operation replaces the members with its result`() throws {
            var a = try Bitset.Static<2> {
                1
                64
            }
            let b = try Bitset.Static<2> {
                64
                100
            }
            a.form { $0.subtract(b) }
            #expect(a == (try Bitset.Static<2> { 1 }))
        }

        @Test
        func `sets with equal members are one member of a Swift set`() throws {
            let a = try Bitset.Static<2> { 1 }
            var b = try Bitset.Static<2> {
                1
                100
            }
            #expect(Swift.Set([a, b]).count == 2)
            try b.remove(100)
            #expect(Swift.Set([a, b]).count == 1)
        }
    }

    @Suite struct `No static bitset builder boundary cases are defined` {}

    @Suite struct `No static bitset builder integration behavior cases are defined` {}
}

enum `Bitset.Fixed Tests` {}

extension `Bitset.Fixed Tests` {
    @Suite
    struct `Fixed bitset builders enforce their capacity boundary` {
        @Test
        func `fixed builders retain members within their capacity`() throws {
            let b = try Bitset.Fixed(capacity: Cardinal(16)) {
                1
                5
                10
            }
            #expect(b.contains(5))
        }

        @Test
        func `forming an operation replaces the members with its result`() throws {
            var a = try Bitset.Fixed(capacity: Cardinal(128)) {
                1
                64
            }
            let b = try Bitset.Fixed(capacity: Cardinal(128)) {
                64
                100
            }
            a.form { $0.subtract(b) }
            #expect(a == (try Bitset.Fixed(capacity: Cardinal(128)) { 1 }))
        }

        @Test
        func `sets with equal members are one member of a Swift set`() throws {
            let a = try Bitset.Fixed(capacity: Cardinal(128)) { 1 }
            var b = try Bitset.Fixed(capacity: Cardinal(128)) {
                1
                100
            }
            #expect(Swift.Set([a, b]).count == 2)
            try b.remove(100)
            #expect(Swift.Set([a, b]).count == 1)
        }

        @Test
        func `fixed builders reject members beyond their capacity`() {
            do throws(Bitset.Fixed.Error) {
                _ = try Bitset.Fixed(capacity: Cardinal(8)) {
                    1
                    100
                }
                Issue.record("expected throw")
            } catch {

            }
        }
    }
}
