import SpriteKit

struct PhysicsCategory {
    static let none:     UInt32 = 0
    static let player:   UInt32 = 0x1 << 0
    static let platform: UInt32 = 0x1 << 1
    static let spring:   UInt32 = 0x1 << 2
}

struct GameConfig {
    static let jumpVelocity:      CGFloat = 750
    static let springMultiplier:  CGFloat = 1.6
    static let gravity:           CGFloat = -18
    static let playerMoveSpeed:   CGFloat = 380
    static let platformWidth:     CGFloat = 80
    static let platformHeight:    CGFloat = 16
    static let baseGap:           CGFloat = 110
    static let maxGapIncrease:    CGFloat = 60
    static let gapScoreThreshold: Int     = 3000
    static let movingPlatformChance: Double = 0.2
    static let crumblingPlatformChance: Double = 0.15
    static let springChance: Double = 0.08
    static let pregenAhead: CGFloat = 900
}

struct Colors {
    static let skyBottom = UIColor(red: 0.05, green: 0.05, blue: 0.20, alpha: 1)
    static let skyMid    = UIColor(red: 0.05, green: 0.18, blue: 0.45, alpha: 1)
    static let skyTop    = UIColor(red: 0.00, green: 0.05, blue: 0.12, alpha: 1)

    static let platformNormal   = UIColor(red: 0.20, green: 0.85, blue: 0.35, alpha: 1)
    static let platformMoving   = UIColor(red: 0.20, green: 0.55, blue: 1.00, alpha: 1)
    static let platformCrumble  = UIColor(red: 0.95, green: 0.55, blue: 0.15, alpha: 1)
    static let spring           = UIColor(red: 1.00, green: 0.85, blue: 0.10, alpha: 1)
    static let scoreText        = UIColor.white
    static let hudBackground    = UIColor(white: 0, alpha: 0.45)
}

struct UserDefaultsKey {
    static let highScore = "sky_hopper_high_score"
    static let playerName = "sky_hopper_player_name"
    static let gamesPlayed = "sky_hopper_games_played"
}

let leaderboardBaseURL = "https://skyhopper-api.eastus.azurecontainer.io"
