import Foundation

struct ScoreEntry: Codable, Identifiable {
    let id: Int
    let playerName: String
    let score: Int
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case playerName = "player_name"
        case score
        case createdAt = "created_at"
    }
}

struct SubmitScoreRequest: Codable {
    let playerName: String
    let score: Int
    let deviceId: String

    enum CodingKeys: String, CodingKey {
        case playerName = "player_name"
        case score
        case deviceId = "device_id"
    }
}

struct LeaderboardResponse: Codable {
    let scores: [ScoreEntry]
    let playerRank: Int?

    enum CodingKeys: String, CodingKey {
        case scores
        case playerRank = "player_rank"
    }
}
