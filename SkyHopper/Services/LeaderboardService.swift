import Foundation

final class LeaderboardService {
    static let shared = LeaderboardService()
    private let session = URLSession.shared
    private let baseURL = leaderboardBaseURL

    private init() {}

    func submitScore(playerName: String, score: Int) async throws -> LeaderboardResponse {
        let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        let body = SubmitScoreRequest(playerName: playerName, score: score, deviceId: deviceId)

        var request = URLRequest(url: URL(string: "\(baseURL)/scores")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(body)
        request.timeoutInterval = 10

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw LeaderboardError.serverError
        }
        return try JSONDecoder().decode(LeaderboardResponse.self, from: data)
    }

    func fetchTopScores(deviceId: String? = nil) async throws -> LeaderboardResponse {
        var urlString = "\(baseURL)/scores?limit=10"
        if let id = deviceId { urlString += "&device_id=\(id)" }

        let (data, response) = try await session.data(from: URL(string: urlString)!)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw LeaderboardError.serverError
        }
        return try JSONDecoder().decode(LeaderboardResponse.self, from: data)
    }
}

enum LeaderboardError: LocalizedError {
    case serverError
    case networkError

    var errorDescription: String? {
        switch self {
        case .serverError: return "Server error. Try again later."
        case .networkError: return "No internet connection."
        }
    }
}
