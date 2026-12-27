import Foundation

enum UpdateChecker {
    static let releases = URL(string: "https://github.com/LemnIQ/TermHere/releases/latest")!
    private static let endpoint = URL(string: "https://api.github.com/repos/LemnIQ/TermHere/releases/latest")!

    enum Result: Equatable {
        case current
        case available(String)
    }

    private struct Release: Decodable {
        let tag_name: String
    }

    static func check(installed: String) async throws -> Result {
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 12)
        request.setValue("TermHere", forHTTPHeaderField: "User-Agent")
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        return try compare(installed: installed, data: data)
    }

    static func compare(installed: String, data: Data) throws -> Result {
        let tag = try JSONDecoder().decode(Release.self, from: data).tag_name
        let latest = tag.hasPrefix("v") ? String(tag.dropFirst()) : tag
        let currentParts = try parts(installed)
        let latestParts = try parts(latest)
        return currentParts.lexicographicallyPrecedes(latestParts) ? .available(latest) : .current
    }

    private static func parts(_ version: String) throws -> [UInt] {
        let fields = version.split(separator: ".", omittingEmptySubsequences: false)
        guard fields.count == 3 else { throw URLError(.cannotParseResponse) }
        return try fields.map { field in
            guard field.allSatisfy({ $0.isASCII && $0.isNumber }), let number = UInt(field) else {
                throw URLError(.cannotParseResponse)
            }
            return number
        }
    }
}
