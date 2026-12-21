internal import _Concurrency

extension Iterator.Async {

    public protocol `Protocol`<Element, Failure>: ~Copyable, ~Escapable {

        associatedtype Element: ~Copyable

        associatedtype Failure: Swift::Error = Never

        mutating func next() async throws(Failure) -> sending Element?
    }
}
