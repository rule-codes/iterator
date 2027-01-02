public import Cardinal
public import Iterator

extension Iterator::Iterator {

    public enum Laws {}
}

extension Iterator::Iterator.Laws {

    public static func yielding<Value: Iterator::Iterator.`Protocol` & ~Copyable & ~Escapable>(
        _ iterator: inout Value,
        _ expected: [Value.Element]
    ) throws(Value.Failure) -> Bool
    where Value.Element: Copyable & Escapable & Equatable {
        var yielded: [Value.Element] = []
        while yielded.count <= expected.count, let element = try iterator.next() {
            yielded.append(element)
        }
        let ended = try iterator.next() == nil
        return yielded == expected && ended
    }

    public static func awaiting<Value: Iterator::Iterator.Async.`Protocol` & ~Copyable & ~Escapable>(
        _ iterator: inout Value,
        _ expected: [Value.Element]
    ) async throws(Value.Failure) -> Bool
    where Value.Element: Copyable & Equatable {
        var yielded: [Value.Element] = []
        while yielded.count <= expected.count, let element = try await iterator.next() {
            yielded.append(element)
        }
        let after = try await iterator.next()
        return yielded == expected && after == nil
    }
}

extension Iterator::Iterator.Laws {

    public static func chunking<Value: Iterator::Iterator.Chunk.`Protocol` & ~Copyable & ~Escapable>(
        _ iterator: inout Value,
        _ expected: [Value.Element],
        maximumCount: Cardinal
    ) throws(Value.Failure) -> Bool
    where Value.Element: Copyable & Equatable {
        var yielded: [Value.Element] = []
        var bounded = true
        while yielded.count <= expected.count {
            let span = try iterator.next(maximumCount: maximumCount)
            if span.isEmpty { break }
            if Cardinal(UInt(span.count)) > maximumCount { bounded = false }
            for index in span.indices { yielded.append(span[index]) }
        }
        let ended = try iterator.next(maximumCount: maximumCount).isEmpty
        return bounded && yielded == expected && ended
    }

    public static func skipping<Value: Iterator::Iterator.Chunk.`Protocol` & ~Copyable & ~Escapable>(
        _ iterator: inout Value,
        _ expected: [Value.Element],
        by offset: Cardinal
    ) throws(Value.Failure) -> Bool
    where Value.Element: Copyable & Equatable {
        let skipped = try iterator.skip(by: offset)
        var passed = 0
        while passed < expected.count, Cardinal(UInt(passed)) < offset { passed += 1 }
        let rest = Array(expected.dropFirst(passed))
        let yields = try chunking(&iterator, rest, maximumCount: Cardinal.max)
        return skipped == Cardinal(UInt(passed)) && yields
    }
}

extension Iterator::Iterator.Laws {

    public static func iterating<Value: Iterable & ~Copyable & ~Escapable>(
        _ value: borrowing Value,
        _ expected: [Value.Iterator.Element]
    ) throws(Value.Iterator.Failure) -> Bool
    where Value.Iterator.Element: Copyable & Equatable {
        var first = value.makeIterator()
        let once = try chunking(&first, expected, maximumCount: Cardinal.max)
        var second = value.makeIterator()
        let again = try chunking(&second, expected, maximumCount: 1)
        return once && again
    }
}
