#if Empty
    import Cardinal
    import Iterator
    import Testing

    @Suite struct `Empty Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Empty Tests`.Unit {
        @Test
        func `empty iterator yields nothing`() {
            var iterator = Empty<Int>().makeIterator()
            #expect(iterator.next() == nil)
        }
    }

    extension `Empty Tests`.`Edge Case` {
        @Test
        func `empty iterator stays exhausted across repeated calls`() {
            var iterator = Empty<String>().makeIterator()
            #expect(iterator.next() == nil)
            #expect(iterator.next() == nil)
            #expect(iterator.next(maximumCount: Cardinal.max).count == 0)
            #expect(iterator.next(maximumCount: Cardinal.zero).count == 0)
        }

        @Test
        func `empty iterates a noncopyable element type`() {
            var iterator = Empty<Token>().makeIterator()
            #expect(iterator.next(maximumCount: Cardinal.max).count == 0)
        }
    }

    extension `Empty Tests`.Integration {
        @Test
        func `empty passes where something to iterate is taken`() {
            func isExhausted<Value: Iterable>(_ value: borrowing Value) -> Bool
            where Value.Iterator.Failure == Never {
                var iterator = value.makeIterator()
                return iterator.next(maximumCount: Cardinal.max).isEmpty
            }
            #expect(isExhausted(Empty<Int>()))
        }

        @Test
        func `empty iterators of a noncopyable element are equal and sendable`() {
            func assertSendable<Value: Sendable>(_: Value) {}
            assertSendable(Empty<Token>().makeIterator())
            #expect(Empty<Token>().makeIterator() == Empty<Token>().makeIterator())
            #expect(Set([Empty<Int>().makeIterator(), Empty<Int>().makeIterator()]).count == 1)
        }
    }

    private struct Token: ~Copyable {}
#endif
