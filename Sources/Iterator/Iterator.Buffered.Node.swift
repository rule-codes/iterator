extension Iterator.Buffered where Base: ~Copyable & ~Escapable, Element: ~Copyable {

    @usableFromInline
    final class Node {
        @usableFromInline var element: Element?
        @usableFromInline let next: Node?
        @inlinable
        init(_ element: consuming Element, next: Node?) {
            self.element = .some(consume element)
            self.next = next
        }
    }
}
