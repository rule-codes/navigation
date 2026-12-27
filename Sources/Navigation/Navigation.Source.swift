public import Tagged

extension Navigation {

    @frozen public struct Source: Hashable {

        public private(set) var next: Navigation.Identity

        public init(next: Navigation.Identity) {
            self.next = next
        }
    }
}

extension Navigation.Source {

    public init() {
        self.init(next: Navigation.Identity(0))
    }

    public mutating func mint() throws(Navigation.Error) -> Navigation.Identity {
        let minted = next
        let (following, overflows) = minted.underlying.addingReportingOverflow(1)
        guard !overflows else { throw Navigation.Error.exhausted }
        next = Navigation.Identity(following)
        return minted
    }
}
