#if Single
    import Cardinal
    import Iterator
    import Testing

    @Suite
    struct `Single Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Single Tests`.Unit {
        @Test
        func `single vends a span iterator yielding its element once`() {
            let single = Single(42)
            var collected: [Int] = []
            single.forEach { collected.append($0) }
            #expect(collected == [42])
        }

        @Test
        func `makeIterator borrows, so the container stays multipass`() {
            let single = Single("x")

            var first: [String] = []
            single.forEach { first.append($0) }
            var second: [String] = []
            single.forEach { second.append($0) }
            #expect(first == ["x"])
            #expect(second == ["x"])
        }
    }

    extension `Single Tests`.`Edge Case` {
        @Test
        func `a zero request lends nothing and keeps the element for the next request`() {
            var iterator = Single(7).makeIterator()
            #expect(iterator.next(maximumCount: Cardinal.zero).count == 0)
            do {
                let first = iterator.next(maximumCount: Cardinal(UInt(2)))
                #expect(first.count == 1)
                #expect(first[0] == 7)
            }
            #expect(iterator.next(maximumCount: Cardinal.one).count == 0)
        }
    }
#endif
