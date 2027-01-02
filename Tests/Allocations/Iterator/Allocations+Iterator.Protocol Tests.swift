#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Iterator
    import Predicate
    import Testing

    extension Allocations {
        @Test
        func `Iterator.Standard.init(_:) allocates nothing`() {
            Self.record("Iterator.Standard.init(_:)", expected: 0) {
                Benchmark.consume(Iterator.Standard(Self.values.makeIterator()))
            }
        }

        @Test
        func `Iterator.Standard.next() allocates nothing`() {
            var iterator = Iterator.Standard(Self.values.makeIterator())
            Self.record("Iterator.Standard.next()", expected: 0) {
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Iterator.Once.init(_:) allocates nothing`() {
            Self.record("Iterator.Once.init(_:)", expected: 0) {
                var once = Iterator.Once(Self.element)
                Benchmark.consume(once.next())
            }
        }

        @Test
        func `Iterator.Once.next() allocates nothing`() {
            var once = Iterator.Once(Self.element)
            Self.record("Iterator.Once.next()", expected: 0) {
                Benchmark.consume(once.next())
            }
        }

        @Test
        func `Iterator.Witness.init(_:) from a source keeps the source in a closure`() {
            // CEILING: the witness's closure captures the source as a mutable variable, so its context is one heap box.
            let source = Iterator.Standard(Self.values.makeIterator())
            Self.record("Iterator.Witness.init(_: Source)", expected: 1) {
                var witness = Iterator.Witness(source)
                Benchmark.consume(witness.next())
            }
        }

        @Test
        func `Iterator.Witness.next() allocates nothing`() {
            var witness = Iterator.repeating(Self.element)
            Self.record("Iterator.Witness.next()", expected: 0) {
                Benchmark.consume(witness.next())
            }
        }

        @Test
        func `Iterator.Buffered.init(_:) allocates nothing`() {
            Self.record("Iterator.Buffered.init(_:)", expected: 0) {
                var buffered = Iterator.Buffered(Iterator.Standard(Self.values.makeIterator()))
                Benchmark.consume(buffered.next())
            }
        }

        @Test
        func `Iterator.Buffered.next() allocates nothing`() {
            var buffered = Iterator.Buffered(Self.values)
            Self.record("Iterator.Buffered.next()", expected: 0) {
                Benchmark.consume(buffered.next())
            }
        }

        @Test
        func `Iterator.Buffered.unread(_:) keeps the element in a node`() {
            // CEILING: an unread element waits in one heap node until the next read takes it back.
            var buffered = Iterator.Buffered(Self.values)
            Self.record("Iterator.Buffered.unread(_:)", expected: 1) {
                buffered.unread(Self.element)
                Benchmark.consume(buffered.next())
            }
        }

        @Test
        func `Iterator.Flattened.init(_:) allocates nothing`() {
            Self.record("Iterator.Flattened.init(_:)", expected: 0) {
                var flattened = Iterator.Flattened(Self.single.makeIterator())
                Benchmark.consume(flattened.next())
            }
        }

        @Test
        func `Iterator.Flattened.next() allocates nothing`() {
            Self.record("Iterator.Flattened.next()", expected: 0) {
                var flattened = Iterator.Flattened(Iterator.Chunk(Self.values.span))
                Benchmark.consume(flattened.next())
                Benchmark.consume(flattened.next())
            }
        }

        @Test
        func `Iterator.Chunk.init(_:) allocates nothing`() {
            Self.record("Iterator.Chunk.init(_:)", expected: 0) {
                var chunk = Iterator.Chunk(Self.values.span)
                Benchmark.consume(chunk.next(maximumCount: Cardinal.zero).count)
            }
        }

        @Test
        func `Iterator.Chunk.next(maximumCount:) allocates nothing`() {
            Self.record("Iterator.Chunk.next(maximumCount:)", expected: 0) {
                var chunk = Iterator.Chunk(Self.values.span)
                Benchmark.consume(chunk.next(maximumCount: Self.bound).count)
            }
        }

        @Test
        func `Iterator.Chunk.Protocol.next() allocates nothing`() {
            Self.record("Iterator.Chunk.`Protocol`.next()", expected: 0) {
                var chunk = Iterator.Chunk(Self.values.span)
                Benchmark.consume(chunk.next())
            }
        }

        @Test
        func `__IteratorChunkProtocol.skip(by:) allocates nothing`() {
            Self.record("__IteratorChunkProtocol.skip(by:)", expected: 0) {
                var chunk = Iterator.Chunk(Self.values.span)
                Benchmark.consume(chunk.skip(by: Cardinal.one))
            }
        }

        @Test
        func `Iterator.Materializing.init(_:) allocates nothing`() {
            Self.record("Iterator.Materializing.init(_:)", expected: 0) {
                var materializing = Iterator.Materializing(Iterator.Standard(Self.values.makeIterator()))
                Benchmark.consume(materializing.next(maximumCount: Cardinal.zero).count)
            }
        }

        @Test
        func `Iterator.Materializing.next(maximumCount:) makes its slot once`() {
            // CEILING: the first read makes the one-element array that holds the lent element; later reads reuse it.
            Self.record("Iterator.Materializing.next(maximumCount:)", expected: 1) {
                var materializing = Iterator.Materializing(Iterator.Standard(Self.values.makeIterator()))
                Benchmark.consume(materializing.next(maximumCount: Self.bound).count)
                Benchmark.consume(materializing.next(maximumCount: Self.bound).count)
            }
        }

        @Test
        func `Cardinal.Limits.forEach(in:_:) allocates nothing`() {
            let range = Cardinal.zero...Self.bound
            Self.record("Cardinal.Limits.forEach(in:_:)", expected: 0) {
                var input = Iterator.Standard(Self.values.makeIterator())
                var sum = 0
                do { try range.forEach(in: &input) { sum += $0 } } catch {}
                Benchmark.consume(sum)
            }
        }

        @Test
        func `Repetition.forEach(in:_:) allocates nothing`() {
            let repetition = Repetition(Cardinal.zero..., operation: Predicate<Swift.Int> { $0 < 3 })
            Self.record("Repetition.forEach(in:_:)", expected: 0) {
                var input = Iterator.Buffered(Self.values)
                var sum = 0
                do { try repetition.forEach(in: &input) { sum += $0 } } catch {}
                Benchmark.consume(sum)
            }
        }

        @Test
        func `Search.Selection.forEach(in:_:) keeps its candidate in an array`() {
            // CEILING: the candidate match is one array, reserved once at the delimiter's length.
            let selection = Search(sequence: [2, 3]).selecting(.end)
            Self.record("Search.Selection.forEach(in:_:)", expected: 1) {
                var input = Iterator.Buffered(Self.values)
                var sum = 0
                do { try selection.forEach(in: &input) { sum += $0 } } catch {}
                Benchmark.consume(sum)
            }
        }
    }
#endif
