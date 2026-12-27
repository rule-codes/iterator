#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Iterator
    import Testing

    extension Allocations {
        static let element: Swift.Int = 1

        @Test
        func `Iterator.repeating(_:) keeps its element in a closure`() {
            // CEILING: the witness's closure captures the element, so its context is one heap box.
            Self.record("Iterator.repeating(_:)", expected: 1) {
                Benchmark.consume(Iterator.repeating(Self.element) as Iterator.Witness<Swift.Int, Never>)
            }
        }
    }
#endif
