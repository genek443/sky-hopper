import SpriteKit

final class GameOverScene: SKScene {

    private let finalScore: Int
    private var playerName: String = ""
    private var submitted = false

    init(size: CGSize, score: Int) {
        self.finalScore = score
        super.init(size: size)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func didMove(to view: SKView) {
        backgroundColor = Colors.skyBottom
        setupStars()
        setupUI()
        updateHighScore()
    }

    // MARK: - Setup

    private func setupStars() {
        for _ in 0..<80 {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.8...1.8))
            star.fillColor = UIColor(white: 1, alpha: CGFloat.random(in: 0.3...0.9))
            star.strokeColor = .clear
            star.position = CGPoint(x: CGFloat.random(in: 0...size.width),
                                    y: CGFloat.random(in: 0...size.height))
            addChild(star)
        }
    }

    private func setupUI() {
        // Title
        let title = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        title.text = "GAME OVER"
        title.fontSize = 44
        title.fontColor = .white
        title.alpha = 0
        title.position = CGPoint(x: size.width / 2, y: size.height * 0.78)
        addChild(title)
        title.run(.sequence([.wait(forDuration: 0.2), .fadeIn(withDuration: 0.5)]))

        // Score
        let scoreTitle = SKLabelNode(fontNamed: "AvenirNext-Medium")
        scoreTitle.text = "YOUR SCORE"
        scoreTitle.fontSize = 16
        scoreTitle.fontColor = UIColor(white: 1, alpha: 0.55)
        scoreTitle.position = CGPoint(x: size.width / 2, y: size.height * 0.65)
        addChild(scoreTitle)

        let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        scoreLabel.text = "\(finalScore)"
        scoreLabel.fontSize = 72
        scoreLabel.fontColor = Colors.platformNormal
        scoreLabel.alpha = 0
        scoreLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.53)
        scoreLabel.name = "scoreLabel"
        addChild(scoreLabel)
        scoreLabel.run(.sequence([.wait(forDuration: 0.4),
                                  SKAction.group([
                                    .fadeIn(withDuration: 0.4),
                                    .sequence([.scale(to: 1.3, duration: 0.15),
                                               .scale(to: 1.0, duration: 0.15)])
                                  ])]))

        // High score badge
        let best = UserDefaults.standard.integer(forKey: UserDefaultsKey.highScore)
        if finalScore >= best {
            let badge = SKLabelNode(fontNamed: "AvenirNext-Bold")
            badge.text = "★ NEW HIGH SCORE ★"
            badge.fontSize = 16
            badge.fontColor = UIColor(red: 1, green: 0.85, blue: 0.2, alpha: 1)
            badge.position = CGPoint(x: size.width / 2, y: size.height * 0.44)
            badge.alpha = 0
            addChild(badge)
            badge.run(.sequence([.wait(forDuration: 0.8), .fadeIn(withDuration: 0.3)]))
        } else {
            let bestLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            bestLabel.text = "Best: \(best)"
            bestLabel.fontSize = 15
            bestLabel.fontColor = UIColor(white: 1, alpha: 0.5)
            bestLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.44)
            addChild(bestLabel)
        }

        // Name prompt
        let namePrompt = SKLabelNode(fontNamed: "AvenirNext-Medium")
        namePrompt.text = "Enter your name for the leaderboard:"
        namePrompt.fontSize = 14
        namePrompt.fontColor = UIColor(white: 1, alpha: 0.7)
        namePrompt.position = CGPoint(x: size.width / 2, y: size.height * 0.35)
        addChild(namePrompt)

        // Name field bg
        let fieldBg = SKShapeNode(rectOf: CGSize(width: 220, height: 44), cornerRadius: 10)
        fieldBg.fillColor = UIColor(white: 1, alpha: 0.10)
        fieldBg.strokeColor = UIColor(white: 1, alpha: 0.25)
        fieldBg.lineWidth = 1
        fieldBg.position = CGPoint(x: size.width / 2, y: size.height * 0.28)
        fieldBg.name = "nameFieldBg"
        addChild(fieldBg)

        let savedName = UserDefaults.standard.string(forKey: UserDefaultsKey.playerName) ?? ""
        let nameLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        nameLabel.text = savedName.isEmpty ? "Tap to enter name…" : savedName
        nameLabel.fontSize = 17
        nameLabel.fontColor = savedName.isEmpty ? UIColor(white: 1, alpha: 0.35) : .white
        nameLabel.verticalAlignmentMode = .center
        nameLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.28)
        nameLabel.name = "nameLabel"
        addChild(nameLabel)

        // Submit button
        addActionButton(text: "SUBMIT SCORE",
                        position: CGPoint(x: size.width / 2, y: size.height * 0.17),
                        primary: true,
                        name: "submitButton")

        // Play again / menu
        addActionButton(text: "PLAY AGAIN",
                        position: CGPoint(x: size.width * 0.30, y: size.height * 0.07),
                        primary: false,
                        name: "playAgainButton")

        addActionButton(text: "MENU",
                        position: CGPoint(x: size.width * 0.70, y: size.height * 0.07),
                        primary: false,
                        name: "menuButton")
    }

    private func addActionButton(text: String, position: CGPoint, primary: Bool, name: String) {
        let w: CGFloat = primary ? 220 : 140
        let bg = SKShapeNode(rectOf: CGSize(width: w, height: 46), cornerRadius: 23)
        bg.fillColor = primary ? Colors.platformNormal : UIColor(white: 1, alpha: 0.12)
        bg.strokeColor = primary ? .clear : UIColor(white: 1, alpha: 0.3)
        bg.lineWidth = 1
        bg.position = position
        bg.zPosition = 5
        bg.name = name
        addChild(bg)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = text
        label.fontSize = primary ? 19 : 16
        label.fontColor = primary ? UIColor(red: 0.05, green: 0.25, blue: 0.05, alpha: 1) : .white
        label.verticalAlignmentMode = .center
        label.position = position
        label.zPosition = 6
        label.name = name
        addChild(label)
    }

    // MARK: - High score

    private func updateHighScore() {
        let prev = UserDefaults.standard.integer(forKey: UserDefaultsKey.highScore)
        if finalScore > prev {
            UserDefaults.standard.set(finalScore, forKey: UserDefaultsKey.highScore)
        }
        let games = UserDefaults.standard.integer(forKey: UserDefaultsKey.gamesPlayed)
        UserDefaults.standard.set(games + 1, forKey: UserDefaultsKey.gamesPlayed)
    }

    // MARK: - Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let tapped = nodes(at: location).compactMap { $0.name }

        if tapped.contains("nameFieldBg") || tapped.contains("nameLabel") {
            showNameInput()
        } else if tapped.contains("submitButton") {
            submitScore()
        } else if tapped.contains("playAgainButton") {
            let game = GameScene(size: size)
            game.scaleMode = .aspectFill
            view?.presentScene(game, transition: .crossFade(withDuration: 0.4))
        } else if tapped.contains("menuButton") {
            let menu = MenuScene(size: size)
            menu.scaleMode = .aspectFill
            view?.presentScene(menu, transition: .crossFade(withDuration: 0.4))
        }
    }

    // MARK: - Name input

    private func showNameInput() {
        guard let view else { return }
        let alert = UIAlertController(title: "Your Name", message: "Enter name for leaderboard", preferredStyle: .alert)
        alert.addTextField { tf in
            tf.placeholder = "Name (max 16 chars)"
            tf.text = UserDefaults.standard.string(forKey: UserDefaultsKey.playerName) ?? ""
            tf.autocorrectionType = .no
        }
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            let name = String((alert.textFields?.first?.text ?? "Player").prefix(16)).trimmingCharacters(in: .whitespaces)
            let final = name.isEmpty ? "Player" : name
            UserDefaults.standard.set(final, forKey: UserDefaultsKey.playerName)
            if let label = self?.childNode(withName: "nameLabel") as? SKLabelNode {
                label.text = final
                label.fontColor = .white
            }
            self?.playerName = final
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        view.window?.rootViewController?.present(alert, animated: true)
    }

    // MARK: - Submit

    private func submitScore() {
        guard !submitted else { return }
        let name = UserDefaults.standard.string(forKey: UserDefaultsKey.playerName) ?? "Player"
        guard !name.isEmpty else { showNameInput(); return }
        submitted = true

        if let btn = childNode(withName: "submitButton") as? SKShapeNode {
            btn.fillColor = UIColor(white: 1, alpha: 0.2)
        }

        Task {
            do {
                let response = try await LeaderboardService.shared.submitScore(playerName: name, score: finalScore)
                await MainActor.run { [weak self] in
                    self?.showSubmitSuccess(rank: response.playerRank)
                }
            } catch {
                await MainActor.run { [weak self] in
                    self?.showSubmitError()
                    self?.submitted = false
                }
            }
        }
    }

    private func showSubmitSuccess(rank: Int?) {
        let msg = rank != nil ? "You're ranked #\(rank!)!" : "Score submitted!"
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.text = "✓ \(msg)"
        label.fontSize = 15
        label.fontColor = Colors.platformNormal
        label.position = CGPoint(x: size.width / 2, y: size.height * 0.12)
        label.alpha = 0
        addChild(label)
        label.run(.fadeIn(withDuration: 0.3))
    }

    private func showSubmitError() {
        let label = SKLabelNode(fontNamed: "AvenirNext-Medium")
        label.text = "Could not submit — check connection"
        label.fontSize = 13
        label.fontColor = UIColor(red: 1, green: 0.4, blue: 0.4, alpha: 1)
        label.position = CGPoint(x: size.width / 2, y: size.height * 0.12)
        label.alpha = 0
        addChild(label)
        label.run(.sequence([.fadeIn(withDuration: 0.3), .wait(forDuration: 3), .fadeOut(withDuration: 0.3)]))
    }
}
