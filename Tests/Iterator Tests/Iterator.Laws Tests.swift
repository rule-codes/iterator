import Cardinal
import Iterator
import Iterator_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

private struct Numbers: Iterable {
    let storage: [Int]

    @_lifetime(borrow self)
    borrowing func makeIterator() -> Iterator::Iterator.Chunk<Int> {
        Iterator::Iterator.Chunk(storage.span)
    }
}

private struct Countdown: Iterator::Iterator.Async.`Protocol` {
    var left: Int

    mutating func next() async -> sending Int? {
        guard left > 0 else { return nil }
        left -= 1
        return left
    }
}

extension Iterator::Iterator.Laws {
    @Suite struct Unit {

        @Test
        func `An iterator yields its elements in order and then stays ended`() {
            var left = 0
            var witness = Iterator::Iterator.Witness<Int, Never> {
                guard left < 3 else { return nil }
                left += 1
                return left
            }
            let keeps = Iterator::Iterator.Laws.yielding(&witness, [1, 2, 3])
            #expect(keeps)
        }

        @Test(.hang)
        func `An asynchronous iterator yields its elements in order and then stays ended`() async {
            var countdown = Countdown(left: 3)
            let keeps = await Iterator::Iterator.Laws.awaiting(&countdown, [2, 1, 0])
            #expect(keeps)
        }

        @Test
        func `A chunk iterator lends no more than asked and stays ended`() {
            let numbers = [10, 20, 30, 40, 50]
            var chunks = Iterator::Iterator.Chunk(numbers.span)
            let keeps = Iterator::Iterator.Laws.chunking(&chunks, numbers, maximumCount: 2)
            #expect(keeps)
        }

        @Test(arguments: [0, 2, 5, 9] as [UInt])
        func `Skipping passes what is there and leaves the rest`(offset: UInt) {
            let numbers = [10, 20, 30, 40, 50]
            var chunks = Iterator::Iterator.Chunk(numbers.span)
            let keeps = Iterator::Iterator.Laws.skipping(&chunks, numbers, by: Cardinal(offset))
            #expect(keeps)
        }

        @Test
        func `Iterating a borrowed value gives the same elements each time`() {
            let keeps = Iterator::Iterator.Laws.iterating(Numbers(storage: [1, 2, 3]), [1, 2, 3])
            #expect(keeps)
        }
    }
}
