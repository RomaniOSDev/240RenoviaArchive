import Foundation

enum AppLinks {
    case privacyPolicy
    case termsOfService

    var urlString: String {
        switch self {
        case .privacyPolicy:
            return "https://renovia240archive.site/privacy/315"
        case .termsOfService:
            return "https://renovia240archive.site/terms/315"
        }
    }

    var url: URL? {
        URL(string: urlString)
    }
}
