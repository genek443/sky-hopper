import SpriteKit

final class MenuScene: SKScene {

    override func didMove(to view: SKView) {
        backgroundColor = Colors.skyBottom
        setupStars()
        setupTitle()
        setupCharacterPreview()
        setupButtons()
        setupHighScore()
        animateIn()
    }

    // MARK: - Setup

    private func setupStars() {
        for _ in 0..<120 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.8...2.0))
            star.fillColor = UIColor(white: 1, alpha: CGFloat.random(in: 0.3...1.0))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                    y: CGFloat.random(in: 0...size.height))
            addChild(star)

            let twinkle = SKAction.sequence([
                SKAction.fadeAlpha(to: CGFloat.random(in: 0.2...0.5), duration: Double.random(in: 0.8...2.0)),
                SKAction.fadeAlpha(to: 1.0, duration: Double.random(in: 0.8...2.0))
            ])
            star.run(.repeatForever(twinkle))
        }
    }

    private func setupTitle() {
        // Shadow
        let shadow = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        shadow.text = "SKY HOPPER"
        shadow.fontSize = 46
        shadow.fontColor = UIColor(white: 0, alpha: 0.4)
        shadow.position = CGPoint(x: size.width / 2 + 3, y: size.height * 0.70 - 3)
        shadow.zPosition = 1
        addChild(shadow)

        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "SKY HOPPER"
        title.fontSize = 46
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.70)
        title.zPosition = 2
        title.name = "titleLabel"
        addChild(title)

        let subtitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        subtitle.text = "How high can you go?"
        subtitle.fontSize = 18
        subtitle.fontColor = UIColor(white: 1, alpha: 0.7)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height * 0.63)
        subtitle.zPosition = 2
        addChild(subtitle)
    }

    private func setupCharacterPreview() {
        let texture = PlayerNode.makeTexture(facingRight: true)
        let preview = SKSpriteNode(texture: texture, color: .clear, size: CGSize(width: 70, height: 84))
        preview.position = CGPoint(x: size.width / 2, y: size.height * 0.46)
        preview.zPosition = 3
        addChild(preview)

        // Idle bob
        let up = SKAction.moveBy(x: 0, y: 8, duration: 0.6)
        up.timingMode = .easeInEaseOut
        preview.run(.repeatForever(.sequence([up, up.reversed()])))
    }

    private func setupButtons() {
        addButton(text: "PLAY",
                  position: CGPoint(x: size.width / 2, y: size.height * 0.28),
                  primary: true,
                  name: "playButton")

        addButton(text: "LEADERBOARD",
                  position: CGPoint(x: size.width / 2, y: size.height * 0.17),
                  primary: false,
                  name: "leaderboardButton")
    }

    private func addButton(text: String, position: CGPoint, primary: Bool, name: String) {
        let bg = SKShapeNode(rectOf: CGSize(width: 220, height: 52), cornerRadius: 26)
        bg.fillColor = primary ? Colors.platformNormal : UIColor(white: 1, alpha: 0.12)
        bg.strokeColor = primary ? .clear : UIColor(white: 1, alpha: 0.3)
        bg.lineWidth = 1.5
        bg.position = position
        bg.zPosition = 5
        bg.name = name
        addChild(bg)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = primary ? 22 : 17
        label.fontColor = primary ? UIColor(red: 0.05, green: 0.25, blue: 0.05, alpha: 1) : .white
        label.verticalAlignmentMode = .center
        label.position = position
        label.zPosition = 6
        label.name = name
        addChild(label)
    }

    private func setupHighScore() {
        let best = UserDefaults.standard.integer(forKey: UserDefaultsKey.highScore)
        guard best > 0 else { return }

        let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
        label.text = "Best: \(best)"
        label.fontSize = 15
        label.fontColor = UIColor(red: 1, green: 0.85, blue: 0.3, alpha: 0.9)
        label.position = CGPoint(x: size.width / 2, y: size.height * 0.09)
        label.zPosition = 5
        addChild(label)
    }

    private func animateIn() {
        let title = childNode(withName: "titleLabel")
        title?.alpha = 0
        title?.run(.fadeIn(withDuration: 0.6))
    }

    // MARK: - Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let tapped = nodes(at: location).compactMap { $0.name }

        if tapped.contains("playButton") {
            pressButton(named: "playButton") {
                let game = GameScene(size: self.size)
                game.scaleMode = .aspectFill
                self.view?.presentScene(game, transition: .push(with: .up, duration: 0.4))
            }
        } else if tapped.contains("leaderboardButton") {
            pressButton(named: "leaderboardButton") {
                self.showLeaderboard()
            }
        }
    }

    private func pressButton(named name: String, action: @escaping () -> Void) {
        guard let node = childNode(withName: name) else { action(); return }
        let scale = SKAction.sequence([
            SKAction.scale(to: 0.94, duration: 0.07),
            SKAction.scale(to: 1.0, duration: 0.07)
        ])
        node.run(scale) { action() }
    }

    private func showLeaderboard() {
        // Present a simple leaderboard overlay
        let overlay = LeaderboardOverlay(size: size)
        overlay.zPosition = 200
        addChild(overlay)
    }
}

// MARK: - Inline Leaderboard Overlay

final class LeaderboardOverlay: SKNode {

    private var isLoading = true

    init(size: CGSize) {
        super.init()

        let bg = SKShapeNode(rectOf: CGSize(width: size.width - 40, height: size.height - 100),
                             cornerRadius: 20)
        bg.fillColor = UIColor(red: 0.05, green: 0.05, blue: 0.18, alpha: 0.97)
        bg.strokeColor = UIColor(white: 1, alpha: 0.15)
        bg.lineWidth = 1
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(bg)

        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "LEADERBOARD"
        title.fontSize = 26
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.82)
        addChild(title)

        let close = SKLabelNode(fontNamed: "AvenirNext-Bold")
        close.text = "✕  Close"
        close.fontSize = 16
        close.fontColor = UIColor(white: 1, alpha: 0.6)
        close.position = CGPoint(x: size.width / 2, y: size.height * 0.10)
        close.name = "closeOverlay"
        addChild(close)

        let loading = SKLabelNode(fontNamed: "AvenirNext-Medium")
        loading.text = "Loading..."
        loading.fontSize = 18
        loading.fontColor = UIColor(white: 1, alpha: 0.5)
        loading.position = CGPoint(x: size.width / 2, y: size.height / 2)
        loading.name = "loadingLabel"
        addChild(loading)

        fetchScores(containerSize: size)
    }

    required init?(coder: NSCoder) { fatalError() }

    private func fetchScores(containerSize: CGSize) {
        Task {
            do {
                let response = try await LeaderboardService.shared.fetchTopScores()
                await MainActor.run { [weak self] in
                    self?.childNode(withName: "loadingLabel")?.removeFromParent()
                    self?.showScores(response.scores, containerSize: containerSize)
                }
            } catch {
                await MainActor.run { [weak self] in
                    if let lbl = self?.childNode(withName: "loadingLabel") as? SKLabelNode {
                        lbl.text = "Could not load scores"
                    }
                }
            }
        }
    }

    private func showScores(_ scores: [ScoreEntry], containerSize: CGSize) {
        let startY = containerSize.height * 0.73
        let rowHeight: CGFloat = 40

        for (index, entry) in scores.prefix(10).enumerated() {
            let y = startY - CGFloat(index) * rowHeight
            let rank = index + 1
            let medal = rank == 1 ? "🥇" : rank == 2 ? "🥈" : rank == 3 ? "🥉" : "\(rank)."

            let row = SKLabelNode(fontNamed: "AvenirNext-Medium")
            row.text = "\(medal)  \(entry.playerName.prefix(14))  —  \(entry.score)"
            row.fontSize = rank <= 3 ? 17 : 15
            row.fontColor = rank == 1 ? UIColor(red: 1, green: 0.85, blue: 0.2, alpha: 1) : .white
            row.position = CGPoint(x: containerSize.width / 2, y: y)
            addChild(row)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let parent = parent else { return }
        let location = touch.location(in: parent)
        let tapped = parent.nodes(at: location).compactMap { $0.name }
        if tapped.contains("closeOverlay") { removeFromParent() }
    }
}
