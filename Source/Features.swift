import Foundation

enum LoginState {
    case active, approval, missing, unregistered, unknown

    func shouldRegister(wanted: Bool?, legacyConfigured: Bool) -> Bool {
        // Older versions did not record explicit opt-out. Preserve an unregistered item.
        switch self {
        case .missing: return wanted ?? true
        case .unregistered: return wanted ?? !legacyConfigured
        default: return false
        }
    }
}

struct Release: Decodable {
    let tag_name: String
    let draft: Bool
    let prerelease: Bool
    struct Asset: Decodable { let name: String; let state: String }
    let assets: [Asset]

    static func components(_ value: String) -> [Int]? {
        let raw = value.hasPrefix("v") ? String(value.dropFirst()) : value
        let parts = raw.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count == 3 else { return nil }
        var numbers = [Int]()
        for part in parts {
            guard part.allSatisfy({ $0.isASCII && $0.isNumber }), let n = Int(part) else { return nil }
            numbers.append(n)
        }
        return numbers
    }

    func newer(than installed: String) throws -> Bool {
        guard !draft, !prerelease, let version = Self.components(tag_name),
              let local = Self.components(installed),
              assets.contains(where: { $0.name == "Luma.zip" && $0.state == "uploaded" })
        else { throw URLError(.cannotParseResponse) }
        return local.lexicographicallyPrecedes(version)
    }

    static func latest() async throws -> Release {
        let url = URL(string: "https://api.github.com/repos/oleg-titov-ai/Luma/releases/latest")!
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue("Luma-macOS", forHTTPHeaderField: "User-Agent")
        let session = URLSession(configuration: .ephemeral)
        defer { session.finishTasksAndInvalidate() }
        let (data, response) = try await session.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(Release.self, from: data)
    }
}
