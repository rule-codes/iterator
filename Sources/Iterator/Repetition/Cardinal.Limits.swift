#if Repetition
    public import Repetition
    public import Cardinal
    public import Either

    extension Cardinal.Limits {

        @inlinable
        var maximum: Cardinal? {
            switch bounds {
            case .empty: nil
            case .bounded(_, let maximum): maximum
            case .atLeast: .max
            }
        }
    }

    extension Cardinal.Limits {

        @inlinable
        public func forEach<S: Iterable & ~Copyable & ~Escapable>(
            from source: borrowing S,
            _ yield: (borrowing S.Iterator.Element) -> Void
        ) throws(Either<Repetition<Self, Void>.Error, S.Iterator.Failure>) where S.Iterator.Element: ~Copyable {
            var iterator = source.makeIterator()
            guard let maximum else { throw .left(.emptyBounds) }
            var remaining = maximum
            while remaining > .zero {
                do throws(S.Iterator.Failure) {
                    let span = try iterator.next(maximumCount: remaining)
                    if span.isEmpty { break }
                    for index in span.indices { yield(span[index]) }
                    remaining = remaining.subtract.saturating(Cardinal(UInt(span.count)))
                } catch { throw .right(error) }
            }
            let count = maximum.subtract.saturating(remaining)
            guard contains(count) else {
                throw .left(.insufficient(actual: count))
            }
        }
    }

#endif

#if Repetition
    public import Repetition
    public import Cardinal
    internal import Predicate
    public import Either

    extension Cardinal.Limits {

        @inlinable
        public func forEach<I: Iterator::Iterator.`Protocol` & ~Copyable & ~Escapable>(
            in input: inout I,
            _ yield: (consuming I.Element) -> Void
        ) throws(Either<Repetition<Self, Void>.Error, I.Failure>)
        where I.Element: ~Copyable & ~Escapable {
            guard let maximum else { throw .left(.emptyBounds) }
            var count = Cardinal.zero
            while count < maximum {
                do throws(I.Failure) {
                    guard let element = try input.next() else { break }
                    yield(element)
                    count = count.add.saturating(.one)
                } catch { throw .right(error) }
            }
            guard contains(count) else {
                throw .left(.insufficient(actual: count))
            }
        }
    }

#endif
