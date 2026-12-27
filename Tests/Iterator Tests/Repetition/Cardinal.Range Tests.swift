#if Repetition
    import Cardinal
    import Either
    import Iterator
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

    private struct Source: Iterable {
        let count: Int
        var fails = false
    }

    extension Source {
        @_lifetime(borrow self)
        borrowing func makeIterator() -> Iterator::Iterator.Materializing<Countdown> {
            Iterator::Iterator.Materializing(Countdown(left: count, fails: fails))
        }
    }

    private typealias Failure<Bounds: Cardinal.Range> = Either<Repetition<Bounds, Void>.Error, Fault>

    @Suite struct `Cardinal.Range Tests` {
        @Test
        func `an unbounded range takes every element of the source`() throws {
            var lent: [Int] = []
            try (Cardinal(UInt(2))...).forEach(from: Source(count: 3)) { lent.append($0) }
            #expect(lent == [3, 2, 1])

            var input = Countdown(left: 3, fails: false)
            var moved: [Int] = []
            try (Cardinal(UInt(2))...).forEach(in: &input) { moved.append($0) }
            #expect(moved == [3, 2, 1])
        }

        @Test
        func `an empty range is refused before the source is read`() {
            var lent: [Int] = []
            #expect(throws: Failure<PartialRangeUpTo<Cardinal>>.left(.emptyBounds)) {
                try (..<Cardinal.zero).forEach(from: Source(count: 3)) { lent.append($0) }
            }
            #expect(lent == [])

            var input = Countdown(left: 3, fails: false)
            #expect(throws: Failure<PartialRangeUpTo<Cardinal>>.left(.emptyBounds)) {
                try (..<Cardinal.zero).forEach(in: &input) { _ in }
            }
            #expect(input.left == 3)
        }

        @Test
        func `too few lent elements are delivered and then reported with their number`() {
            var lent: [Int] = []
            #expect(throws: Failure<ClosedRange<Cardinal>>.left(.insufficient(actual: Cardinal(UInt(2))))) {
                try (Cardinal(UInt(3))...Cardinal(UInt(5))).forEach(from: Source(count: 2)) { lent.append($0) }
            }
            #expect(lent == [2, 1])
        }

        @Test
        func `a failure of the source surfaces after the elements before it`() {
            var lent: [Int] = []
            #expect(throws: Failure<PartialRangeFrom<Cardinal>>.right(.unavailable)) {
                try (Cardinal.zero...).forEach(from: Source(count: 2, fails: true)) { lent.append($0) }
            }
            #expect(lent == [2, 1])

            var input = Countdown(left: 2, fails: true)
            var moved: [Int] = []
            #expect(throws: Failure<PartialRangeFrom<Cardinal>>.right(.unavailable)) {
                try (Cardinal.zero...).forEach(in: &input) { moved.append($0) }
            }
            #expect(moved == [2, 1])
        }
    }
#endif
