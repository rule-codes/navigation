public import Tagged

@frozen public enum Navigation {}

extension Navigation {

    public typealias Identity = Tagged<Navigation, UInt64>
}
