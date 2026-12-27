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
        for destination in placed where destination.identity == identity {
            return true
        }
        return false
    }

    public func destination(_ identity: Navigation.Identity) -> Navigation.Destination<Value>? {
        for destination in placed where destination.identity == identity {
            return destination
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
    ) throws(Navigation.Error) -> Navigation.Identity {
        var identity = try source.mint()
        while contains(identity) {
            identity = try source.mint()
        }
        placed.append(Navigation.Destination(identity: identity, value: value))
        return identity
    }

    public mutating func pop() -> Navigation.Destination<Value>? {
        placed.popLast()
    }

    public mutating func pop(to identity: Navigation.Identity) throws(Navigation.Error) {
        var position = 0
        while position < placed.count {
            let found = placed[position].identity == identity
            position += 1
            if found {
                placed.removeLast(placed.count - position)
                return
            }
        }
        throw Navigation.Error.unknown(identity)
    }

    @discardableResult
    public mutating func pop(
        through identity: Navigation.Identity
    ) throws(Navigation.Error) -> [Navigation.Destination<Value>] {
        var position = 0
        while position < placed.count {
            if placed[position].identity == identity {
                let popped = Array(placed[position...])
                placed.removeLast(popped.count)
                return popped
            }
            position += 1
        }
        throw Navigation.Error.unknown(identity)
    }
}

extension Navigation.Stack {

    public mutating func modify<Output>(
        _ identity: Navigation.Identity,
        _ change: (inout Value) -> Output
    ) throws(Navigation.Error) -> Output {
        var position = 0
        while position < placed.count {
            if placed[position].identity == identity {
                return change(&placed[position].value)
            }
            position += 1
        }
        throw Navigation.Error.unknown(identity)
    }

    public mutating func modify<Output>(
        at position: Index,
        _ change: (inout Value) -> Output
    ) throws(Navigation.Error) -> Output {
        guard position >= 0, position < placed.count else {
            throw Navigation.Error.vacant(position)
        }
        return change(&placed[position].value)
    }

    @discardableResult
    public mutating func replace(
        _ destinations: some Swift.Sequence<Navigation.Destination<Value>>
    ) throws(Navigation.Error) -> Navigation.Stack<Value>.Change {
        let next = try Self(destinations)
        var left: [Element] = []
        for destination in placed where !next.contains(destination.identity) {
            left.append(destination)
        }
        var stayed: [Element] = []
        var came: [Element] = []
        for destination in next.placed {
            if contains(destination.identity) { stayed.append(destination) } else { came.append(destination) }
        }
        self = next
        return Change(left: left, stayed: stayed, came: came)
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
