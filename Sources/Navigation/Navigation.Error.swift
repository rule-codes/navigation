extension Navigation {

    @frozen public enum Error: Swift.Error, Hashable {

        case unknown(Navigation.Identity)

        case duplicate(Navigation.Identity)

        case vacant(Int)

        case occupied(Navigation.Presentation.Mode)

        case repeated(Navigation.Role)

        case exhausted
    }
}
