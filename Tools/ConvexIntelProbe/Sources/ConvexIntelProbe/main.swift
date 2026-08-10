@preconcurrency import Combine
@preconcurrency import ConvexMobile
import Foundation

private struct CatalogEntry: Decodable {
    let id: String
    let kind: String
}

@main
private enum ConvexIntelProbe {
    static func main() async throws {
        guard CommandLine.arguments.count == 2 else {
            throw ProbeError.usage
        }

        let deploymentURL = CommandLine.arguments[1]
        guard let url = URL(string: deploymentURL),
              url.scheme == "https",
              url.host() != nil
        else {
            throw ProbeError.invalidDeploymentURL
        }

        let client = ConvexClient(deploymentUrl: deploymentURL)
        let publisher: AnyPublisher<[CatalogEntry], ClientError> = client.subscribe(
            to: "models:list",
            with: ["catalogVersion": 3.0]
        )

        for try await entries in publisher.first().values {
            guard !entries.isEmpty else {
                throw ProbeError.emptyCatalog
            }
            let kinds = Set(entries.map(\.kind)).sorted().joined(separator: ",")
            print("catalog_count=\(entries.count) kinds=\(kinds)")
            return
        }

        throw ProbeError.noCatalogValue
    }
}

private enum ProbeError: LocalizedError {
    case usage
    case invalidDeploymentURL
    case emptyCatalog
    case noCatalogValue

    var errorDescription: String? {
        switch self {
        case .usage:
            "Usage: swift run ConvexIntelProbe <https://deployment.convex.cloud>"
        case .invalidDeploymentURL:
            "The deployment URL must be a valid HTTPS URL."
        case .emptyCatalog:
            "The backend returned an empty model catalog."
        case .noCatalogValue:
            "The model catalog subscription completed without a value."
        }
    }
}
