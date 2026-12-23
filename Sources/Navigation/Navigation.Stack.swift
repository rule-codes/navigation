extension Navigation {

    @frozen public struct Stack<Value> {

        var placed: [Navigation.Destination<Value>]

        public init() {
            self.placed = []
        }
    }
}

extension Navigation.Stack {

    public init(
        _ destinations: some Swift.Sequence<Navigation.Destination<Value>>
    ) throws(Navigation.Error) {
        self.init()
        for destination in destinations {
            try push(destination)
        }
    }
}

extension Navigation.Stack {

    public var top: Navigation.Destination<Value>? {
        placed.last
    }

    public func contains(_ identity: Navigation.Identity) -> Bool {
        position(of: identity) != nil
    }

    public func destination(_ identity: Navigation.Identity) -> Navigation.Destination<Value>? {
        position(of: identity).map { placed[$0] }
    }

    func position(of identity: Navigation.Identity) -> Int? {
        var index = placed.startIndex
        while index < placed.endIndex {
            if placed[index].identity == identity { return index }
            index += 1
        }
        return nil
    }
}

extension Navigation.Stack {

    public mutating func push(
        _ destination: Navigation.Destination<Value>
    ) throws(Navigation.Error) {
        guard !contains(destination.identity) else {
            throw Navigation.Error.duplicate(destination.identity)
        }
        placed.append(destination)
    }

    @discardableResult
    public mutating func push(
        _ value: Value,
        from source: inout Navigation.Source
    ) -> Navigation.Identity {
        var identity = source.mint()
        while contains(identity) {
            identity = source.mint()
        }
        placed.append(Navigation.Destination(identity: identity, value: value))
        return identity
    }

    public mutating func pop() -> Navigation.Destination<Value>? {
        placed.popLast()
    }

    public mutating func pop(to identity: Navigation.Identity) throws(Navigation.Error) {
        guard let position = position(of: identity) else {
            throw Navigation.Error.unknown(identity)
        }
        placed.removeSubrange(placed.index(after: position)...)
    }

    @discardableResult
    public mutating func pop(
        through identity: Navigation.Identity
    ) throws(Navigation.Error) -> [Navigation.Destination<Value>] {
        guard let position = position(of: identity) else {
            throw Navigation.Error.unknown(identity)
        }
        let popped: [Navigation.Destination<Value>] = Array(placed[position...])
        placed.removeSubrange(position...)
        return popped
    }
}

extension Navigation.Stack {

    public mutating func modify<Output>(
        _ identity: Navigation.Identity,
        _ change: (inout Value) -> Output
    ) throws(Navigation.Error) -> Output {
        guard let position = position(of: identity) else {
            throw Navigation.Error.unknown(identity)
        }
        return change(&placed[position].value)
    }

    public mutating func modify<Output>(
        at position: Index,
        _ change: (inout Value) -> Output
    ) throws(Navigation.Error) -> Output {
        guard placed.indices.contains(position) else {
            throw Navigation.Error.vacant(position)
        }
        return change(&placed[position].value)
    }

    @discardableResult
    public mutating func replace(
        _ destinations: some Swift.Sequence<Navigation.Destination<Value>>
    ) throws(Navigation.Error) -> Navigation.Stack<Value>.Change {
        let next = try Self(destinations)
        let change = Change(
            left: placed.filter { !next.contains($0.identity) },
            stayed: next.placed.filter { contains($0.identity) },
            came: next.placed.filter { !contains($0.identity) }
        )
        self = next
        return change
    }
}

extension Navigation.Stack: Swift.Sendable where Value: Swift.Sendable {}

extension Navigation.Stack: Swift.Equatable where Value: Swift.Equatable {}

extension Navigation.Stack: Swift.Hashable where Value: Swift.Hashable {}

extension Navigation.Stack: Swift.RandomAccessCollection {

    public typealias Element = Navigation.Destination<Value>

    public typealias Index = Int

    public var startIndex: Index { placed.startIndex }

    public var endIndex: Index { placed.endIndex }

    public subscript(position: Index) -> Navigation.Destination<Value> {
        placed[position]
    }
}
