#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Iterator
    import Predicate
    import Testing

    extension Allocations {
        // WHY: never mutated after init; the counts read it so the calls are not folded at compile time.
        nonisolated(unsafe) static let values: [Swift.Int] = [1, 2, 3]
        // WHY: never mutated after init; the counts read it so the calls are not folded at compile time.
        nonisolated(unsafe) static let single: Single<Swift.Int> = Single(1)
        // WHY: never mutated after init; the counts read it so the calls are not folded at compile time.
        nonisolated(unsafe) static let bound: Cardinal = Cardinal(Swift.UInt(3))

        @inline(__always)
        static func containsInGeneral<S: Iterable>(_ source: borrowing S) -> Swift.Bool
        where S.Iterator.Element == Swift.Int {
            do {
                return try source.contains(where: { (element: borrowing Swift.Int) throws(Never) -> Swift.Bool in element == 2 })
            } catch {
                return false
            }
        }

        @inline(__always)
        static func firstInGeneral<S: Iterable>(_ source: borrowing S) -> Swift.Int?
        where S.Iterator.Element == Swift.Int {
            do {
                return try source.first(where: { (element: borrowing Swift.Int) throws(Never) -> Swift.Bool in element == 1 })
            } catch {
                return nil
            }
        }

        @inline(__always)
        static func forEachInGeneral<S: Iterable>(_ source: borrowing S) -> Swift.Int
        where S.Iterator.Element == Swift.Int {
            var sum = 0
            do {
                try source.forEach { (element: borrowing Swift.Int) throws(Never) in sum += element }
            } catch {}
            return sum
        }

        @inline(__always)
        static func reduceInGeneral<S: Iterable>(_ source: borrowing S) -> Swift.Int
        where S.Iterator.Element == Swift.Int {
            do {
                return try source.reduce(into: 0) { (sum: inout Swift.Int, element: borrowing Swift.Int) throws(Never) in
                    sum += element
                }
            } catch {
                return 0
            }
        }

        @Test
        func `Iterable.contains(where:) allocates nothing`() {
            Self.record("Iterable.contains(where: (borrowing Iterator.Element) throws(E) -> Bool)", expected: 0) {
                Benchmark.consume(Self.single.contains(where: { $0 == 1 }))
                Benchmark.consume(Self.containsInGeneral(Self.single))
            }
        }

        @Test
        func `Iterable.first(where:) allocates nothing`() {
            Self.record("Iterable.first(where: (borrowing Iterator.Element) throws(E) -> Bool)", expected: 0) {
                Benchmark.consume(Self.single.first(where: { $0 == 1 }))
                Benchmark.consume(Self.firstInGeneral(Self.single))
            }
        }

        @Test
        func `Iterable.allSatisfy(_:) allocates nothing`() {
            Self.record("Iterable.allSatisfy(_:)", expected: 0) {
                Benchmark.consume(Self.single.allSatisfy { $0 > 0 })
            }
        }

        @Test
        func `Iterable.forEach(_:) allocates nothing`() {
            Self.record("Iterable.forEach(_: (borrowing Iterator.Element) throws(E) -> Void)", expected: 0) {
                var sum = 0
                Self.single.forEach { sum += $0 }
                Benchmark.consume(sum)
                Benchmark.consume(Self.forEachInGeneral(Self.single))
            }
        }

        @Test
        func `Iterable.reduce(into:_:) allocates nothing`() {
            Self.record(
                "Iterable.reduce(into: Result, _: (inout Result, borrowing Iterator.Element) throws(E) -> Void)",
                expected: 0
            ) {
                Benchmark.consume(Self.single.reduce(into: 0) { $0 += $1 })
                Benchmark.consume(Self.reduceInGeneral(Self.single))
            }
        }

        @Test
        func `Iterable.buffered() allocates nothing`() {
            Self.record("Iterable.buffered()", expected: 0) {
                var buffered = Self.single.buffered()
                Benchmark.consume(buffered.next())
            }
        }

        @Test
        func `Single.makeIterator() allocates nothing`() {
            Self.record("Single.makeIterator()", expected: 0) {
                Benchmark.consume(Self.single.makeIterator())
            }
        }

        @Test
        func `Single.Iterator.init(_:) allocates nothing`() {
            Self.record("Single.Iterator.init(_:)", expected: 0) {
                Benchmark.consume(Single<Swift.Int>.Iterator(Self.element))
            }
        }

        @Test
        func `Single.Iterator.next(maximumCount:) allocates nothing`() {
            var iterator = Self.single.makeIterator()
            Self.record("Single.Iterator.next(maximumCount:)", expected: 0) {
                Benchmark.consume(iterator.next(maximumCount: Self.bound).count)
            }
        }

        @Test
        func `Cardinal.Range.forEach(from:_:) allocates nothing`() {
            let range = Cardinal.zero...Self.bound
            Self.record("Cardinal.Range.forEach(from:_:)", expected: 0) {
                var sum = 0
                do { try range.forEach(from: Self.single) { sum += $0 } } catch {}
                Benchmark.consume(sum)
            }
        }
    }
#endif
