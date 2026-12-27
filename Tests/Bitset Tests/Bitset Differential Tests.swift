import Testing

@testable import Bitset

enum `Bitset Differential Tests` {}

extension `Bitset Differential Tests` {
    @Suite
    struct `Bitset operations agree with finite integer sets` {
        private func ordinals(_ values: Set<Int>) -> Set<Ordinal> {
            Set(values.map { Ordinal(UInt(bitPattern: $0)) })
        }

        private func members(_ value: Bitset.Fixed) -> Set<Ordinal> {
            var result: Set<Ordinal> = []
            value.forEach { result.insert($0) }
            return result
        }

        private func members<let words: Int>(_ value: Bitset.Static<words>) -> Set<Ordinal> {
            var result: Set<Ordinal> = []
            value.forEach { result.insert($0) }
            return result
        }

        @Test(arguments: [UInt64(1), 23, 901])
        func `mixed mutations preserve membership across dynamic fixed and static storage`(
            _ seed: UInt64
        ) throws {
            var dynamic = try Bitset(capacity: Cardinal(UInt(bitPattern: 192)))
            var fixed = try Bitset.Fixed(capacity: Cardinal(UInt(bitPattern: 192)))
            var inline = Bitset.Static<3>()
            var expected: Set<Int> = []
            var state = seed
            for step in 0..<600 {
                state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
                let member = Int((state >> 16) % 192)
                if state & 4 == 0 {
                    let inserted = expected.insert(member).inserted
                    let dynamicInserted = try dynamic.insert(Ordinal(UInt(bitPattern: member)))
                    let fixedInserted = try fixed.insert(Ordinal(UInt(bitPattern: member)))
                    let staticInserted = try inline.insert(Ordinal(UInt(bitPattern: member)))
                    #expect(dynamicInserted == inserted)
                    #expect(fixedInserted == inserted)
                    #expect(staticInserted == inserted)
                } else {
                    let removed = expected.remove(member) != nil
                    let dynamicRemoved = try dynamic.remove(Ordinal(UInt(bitPattern: member)))
                    let fixedRemoved = try fixed.remove(Ordinal(UInt(bitPattern: member)))
                    let staticRemoved = try inline.remove(Ordinal(UInt(bitPattern: member)))
                    #expect(dynamicRemoved == removed)
                    #expect(fixedRemoved == removed)
                    #expect(staticRemoved == removed)
                }
                #expect(dynamic.count == expected.count)
                #expect(fixed.count == expected.count)
                #expect(inline.count == expected.count)
                #expect(dynamic.min == expected.min().map { Ordinal(UInt(bitPattern: $0)) })
                #expect(dynamic.max == expected.max().map { Ordinal(UInt(bitPattern: $0)) })
                if step.isMultiple(of: 25) {
                    #expect(Array(dynamic) == expected.sorted().map { Ordinal(UInt(bitPattern: $0)) })
                    #expect(members(fixed) == ordinals(expected))
                    #expect(members(inline) == ordinals(expected))
                }
            }
            dynamic.removeAll()
            fixed.removeAll()
            inline.removeAll()
            #expect(dynamic.isEmpty && fixed.isEmpty && inline.isEmpty)
            #expect(dynamic.capacity == 192 && fixed.capacity == 192 && inline.capacity == 192)
        }

        @Test(arguments: [0, 1, 63, 64, 65, 127, 128, 129, 191, 192, 193])
        func `algebra and relations preserve members across unequal partial word capacities`(
            _ leftCapacity: Int
        ) throws {
            let rightCapacity = 193 - leftCapacity
            let leftMembers = Set((0..<leftCapacity).filter { $0.isMultiple(of: 3) || $0 % 64 == 63 })
            let rightMembers = Set((0..<rightCapacity).filter { $0.isMultiple(of: 5) || $0 % 64 == 0 })
            var left = try Bitset(capacity: Cardinal(UInt(bitPattern: leftCapacity)))
            var right = try Bitset(capacity: Cardinal(UInt(bitPattern: rightCapacity)))
            for value in leftMembers { try left.insert(Ordinal(UInt(bitPattern: value))) }
            for value in rightMembers { try right.insert(Ordinal(UInt(bitPattern: value))) }
            let union = left.algebra.union(right)
            let intersection = left.algebra.intersection(right)
            let subtraction = left.algebra.subtract(right)
            let symmetric = left.algebra.symmetric.difference(right)
            #expect(Set(union) == ordinals(leftMembers.union(rightMembers)))
            #expect(Set(intersection) == ordinals(leftMembers.intersection(rightMembers)))
            #expect(Set(subtraction) == ordinals(leftMembers.subtracting(rightMembers)))
            #expect(Set(symmetric) == ordinals(leftMembers.symmetricDifference(rightMembers)))
            #expect(union.capacity == max(leftCapacity, rightCapacity))
            #expect(symmetric.capacity == max(leftCapacity, rightCapacity))
            #expect(intersection.capacity == leftCapacity)
            #expect(subtraction.capacity == leftCapacity)
            #expect(left.relation.isSubset(of: right) == leftMembers.isSubset(of: rightMembers))
            #expect(left.relation.isSuperset(of: right) == leftMembers.isSuperset(of: rightMembers))
            #expect(left.relation.isDisjoint(with: right) == leftMembers.isDisjoint(with: rightMembers))
            #expect(left.algebra.union(right) == right.algebra.union(left))
            #expect(
                left.algebra.symmetric.difference(right) == right.algebra.symmetric.difference(left)
            )
            let before = left
            var updated = left
            updated.form { $0.union(right) }
            #expect(updated == union)
            #expect(left == before && Set(left) == ordinals(leftMembers))
            let compact = try Bitset(leftMembers)
            #expect(compact == left)
            #expect(Set([compact, left]).count == 1)

            let fixedCapacity = max(leftCapacity, rightCapacity)
            var fixedLeft = try Bitset.Fixed(capacity: Cardinal(UInt(bitPattern: fixedCapacity)))
            var fixedRight = try Bitset.Fixed(capacity: Cardinal(UInt(bitPattern: fixedCapacity)))
            var staticLeft = Bitset.Static<4>()
            var staticRight = Bitset.Static<4>()
            for value in leftMembers {
                try fixedLeft.insert(Ordinal(UInt(bitPattern: value)))
                try staticLeft.insert(Ordinal(UInt(bitPattern: value)))
            }
            for value in rightMembers {
                try fixedRight.insert(Ordinal(UInt(bitPattern: value)))
                try staticRight.insert(Ordinal(UInt(bitPattern: value)))
            }
            #expect(members(fixedLeft.algebra.union(fixedRight)) == ordinals(leftMembers.union(rightMembers)))
            #expect(
                members(fixedLeft.algebra.intersection(fixedRight))
                    == ordinals(leftMembers.intersection(rightMembers))
            )
            #expect(
                members(fixedLeft.algebra.subtract(fixedRight)) == ordinals(leftMembers.subtracting(rightMembers))
            )
            #expect(
                members(fixedLeft.algebra.symmetric.difference(fixedRight))
                    == ordinals(leftMembers.symmetricDifference(rightMembers))
            )
            #expect(
                fixedLeft.relation.isSubset(of: fixedRight) == leftMembers.isSubset(of: rightMembers)
            )
            #expect(
                fixedLeft.relation.isSuperset(of: fixedRight)
                    == leftMembers.isSuperset(of: rightMembers)
            )
            #expect(
                fixedLeft.relation.isDisjoint(with: fixedRight)
                    == leftMembers.isDisjoint(with: rightMembers)
            )
            #expect(members(staticLeft.algebra.union(staticRight)) == ordinals(leftMembers.union(rightMembers)))
            #expect(
                members(staticLeft.algebra.intersection(staticRight))
                    == ordinals(leftMembers.intersection(rightMembers))
            )
            #expect(
                members(staticLeft.algebra.subtract(staticRight))
                    == ordinals(leftMembers.subtracting(rightMembers))
            )
            #expect(
                members(staticLeft.algebra.symmetric.difference(staticRight))
                    == ordinals(leftMembers.symmetricDifference(rightMembers))
            )
            #expect(
                staticLeft.relation.isSubset(of: staticRight) == leftMembers.isSubset(of: rightMembers)
            )
            #expect(
                staticLeft.relation.isSuperset(of: staticRight)
                    == leftMembers.isSuperset(of: rightMembers)
            )
            #expect(
                staticLeft.relation.isDisjoint(with: staticRight)
                    == leftMembers.isDisjoint(with: rightMembers)
            )
        }

        @Test(arguments: [0, 1, 63, 64, 65, 130], [0, 1, 63, 64, 65, 130])
        func `fixed sets of any two capacities combine as finite integer sets`(
            _ leftCapacity: Int,
            _ rightCapacity: Int
        ) throws {
            let leftMembers = Set((0..<leftCapacity).filter { $0 % 3 != 1 })
            let rightMembers = Set((0..<rightCapacity).filter { $0 % 2 == 0 || $0 == rightCapacity - 1 })
            var left = try Bitset.Fixed(capacity: Cardinal(UInt(leftCapacity)))
            var right = try Bitset.Fixed(capacity: Cardinal(UInt(rightCapacity)))
            for value in leftMembers { try left.insert(Ordinal(UInt(value))) }
            for value in rightMembers { try right.insert(Ordinal(UInt(value))) }

            let union = left.algebra.union(right)
            let intersection = left.algebra.intersection(right)
            let subtraction = left.algebra.subtract(right)
            let symmetric = left.algebra.symmetric.difference(right)
            #expect(members(union) == ordinals(leftMembers.union(rightMembers)))
            #expect(members(intersection) == ordinals(leftMembers.intersection(rightMembers)))
            #expect(members(subtraction) == ordinals(leftMembers.subtracting(rightMembers)))
            #expect(members(symmetric) == ordinals(leftMembers.symmetricDifference(rightMembers)))
            #expect(union.capacity == max(leftCapacity, rightCapacity))
            #expect(symmetric.capacity == max(leftCapacity, rightCapacity))
            #expect(intersection.capacity == leftCapacity)
            #expect(subtraction.capacity == leftCapacity)
            #expect(union.isEmpty == leftMembers.union(rightMembers).isEmpty)
            #expect(left.relation.isSubset(of: right) == leftMembers.isSubset(of: rightMembers))
            #expect(left.relation.isSuperset(of: right) == leftMembers.isSuperset(of: rightMembers))
            #expect(left.relation.isDisjoint(with: right) == leftMembers.isDisjoint(with: rightMembers))
        }
    }
}
