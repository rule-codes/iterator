#if Repetition
    import Cardinal
    import Either
    import Iterator
    import Predicate
    import Repetition
    import Testing

    private enum Fault: Swift::Error, Equatable { case unavailable }

    private struct Countdown: Iterator::Iterator.`Protocol` {
        var left: Int
        let fails: Bool
    }

    extension Countdown {
        mutating func next() throws(Fault) -> Int? {
            guard left > 0 else {
                if fails { throw .unavailable }
                return nil
            }
            defer { left -= 1 }
            return left
        }
    }

    private typealias Failure<Bounds: Cardinal.Range> = Either<Repetition<Bounds, Void>.Error, Fault>

    @Suite struct `Repetition where Bounds is Cardinal.Range Tests` {
        @Test
        func `the end of the input ends an unbounded repetition`() throws {
            var input = Iterator::Iterator.Buffered(Countdown(left: 3, fails: false))
            var taken: [Int] = []
            try Repetition(Cardinal.zero..., operation: Predicate<Int> { $0 > 0 }).forEach(in: &input) { taken.append($0) }
            #expect(taken == [3, 2, 1])
        }

        @Test
        func `an empty range is refused before the input is read`() throws {
            var input = Iterator::Iterator.Buffered(Countdown(left: 3, fails: false))
            #expect(throws: Failure<PartialRangeUpTo<Cardinal>>.left(.emptyBounds)) {
                try Repetition(..<Cardinal.zero, operation: Predicate<Int> { $0 > 0 }).forEach(in: &input) { _ in }
            }
            #expect(try input.next() == 3)
        }

        @Test
        func `too few matches are reported with their number and the rejected element stays`() throws {
            var input = Iterator::Iterator.Buffered(Countdown(left: 3, fails: false))
            var taken: [Int] = []
            #expect(throws: Failure<PartialRangeFrom<Cardinal>>.left(.insufficient(actual: Cardinal(UInt(2))))) {
                try Repetition(Cardinal(UInt(3))..., operation: Predicate<Int> { $0 > 1 }).forEach(in: &input) { taken.append($0) }
            }
            #expect(taken == [3, 2])
            #expect(try input.next() == 1)
        }

        @Test
        func `a failure of the input surfaces after the elements before it`() {
            var input = Iterator::Iterator.Buffered(Countdown(left: 2, fails: true))
            var taken: [Int] = []
            #expect(throws: Failure<PartialRangeFrom<Cardinal>>.right(.unavailable)) {
                try Repetition(Cardinal.zero..., operation: Predicate<Int> { $0 > 0 }).forEach(in: &input) { taken.append($0) }
            }
            #expect(taken == [2, 1])
        }
    }
#endif
