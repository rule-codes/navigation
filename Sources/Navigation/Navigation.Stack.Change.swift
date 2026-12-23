extension Navigation.Stack {

    @frozen public struct Change {

        public let left: [Navigation.Destination<Value>]

        public let stayed: [Navigation.Destination<Value>]

        public let came: [Navigation.Destination<Value>]

        public init(
            left: [Navigation.Destination<Value>],
            stayed: [Navigation.Destination<Value>],
            came: [Navigation.Destination<Value>]
        ) {
            self.left = left
            self.stayed = stayed
            self.came = came
        }
    }
}

extension Navigation.Stack.Change: Swift.Sendable where Value: Swift.Sendable {}

extension Navigation.Stack.Change: Swift.Equatable where Value: Swift.Equatable {}

extension Navigation.Stack.Change: Swift.Hashable where Value: Swift.Hashable {}
