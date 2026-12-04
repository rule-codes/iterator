#if Single
    public import Single

    extension Single: Iterable where Element: Copyable {

        @inlinable
        @_lifetime(borrow self)
        public borrowing func makeIterator()
            -> Iterator::Iterator.Materializing<Iterator::Iterator.Once<Element>>
        {
            Iterator::Iterator.Materializing(Iterator::Iterator.Once(element))
        }
    }
#endif
