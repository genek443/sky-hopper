import SpriteKit
import CoreMotion

final class GameScene: SKScene, SKPhysicsContactDelegate {

    // MARK: - Nodes
    private let player = PlayerNode()
    private let cameraNode = SKCameraNode()
    private var scoreLabel = SKLabelNode()
    private var altitudeLabel = SKLabelNode()
    private var platforms: [PlatformNode] = []
    private var backgroundLayers: [SKNode] = []

    // MARK: - State
    private var score = 0
    private var maxPlayerY: CGFloat = 0
    private var nextPlatformY: CGFloat = 0
    private var gameOver = false
    private var lastUpdateTime: TimeInterval = 0
    private let motionManager = CMMotionManager()

    // MARK: - Screen metrics
    private var screenWidth: CGFloat { size.width }
    private var screenHeight: CGFloat { size.height }

    // MARK: - Scene lifecycle

    override func didMove(to view: SKView) {
        setupWorld()
        setupBackground()
        setupInitialPlatforms()
        setupPlayer()
        setupCamera()
        setupHUD()
        setupMotion()
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector(dx: 0, dy: GameConfig.gravity)
    }

    override func willMove(from view: SKView) {
        motionManager.stopAccelerometerUpdates()
    }

    // MARK: - Setup

    private func setupWorld() {
        backgroundColor = Colors.skyBottom
    }

    private func setupBackground() {
        spawnStarLayer(count: 80, speed: 0.05, zPos: -5)
        spawnStarLayer(count: 40, speed: 0.12, zPos: -4)
    }

    private func spawnStarLayer(count: Int, speed: Double, zPos: CGFloat) {
        let layer = SKNode()
        layer.zPosition = zPos
        for _ in 0..<count {
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 0.8...2.2))
            star.fillColor = UIColor(white: 1, alpha: CGFloat.random(in: 0.4...1.0))
            star.strokeColor = .clear
            star.position = CGPoint(
                x: CGFloat.random(in: 0...screenWidth),
                y: CGFloat.random(in: 0...screenHeight * 60)
            )
            layer.addChild(star)
        }
        addChild(layer)
        backgroundLayers.append(layer)
    }

    private func setupInitialPlatforms() {
        // First platform directly under the player so they don't fall immediately
        let startPlatform = PlatformNode.spawn(atY: 160, screenWidth: screenWidth, score: 0)
        startPlatform.position.x = screenWidth / 2
        addChild(startPlatform)
        platforms.append(startPlatform)
        nextPlatformY = 160 + GameConfig.baseGap

        // Pre-generate a screen's worth of platforms
        generatePlatforms(upTo: screenHeight * 1.5)
    }

    private func setupPlayer() {
        player.position = CGPoint(x: screenWidth / 2, y: 240)
        addChild(player)
        player.jump()
        maxPlayerY = player.position.y
    }

    private func setupCamera() {
        camera = cameraNode
        cameraNode.position = CGPoint(x: screenWidth / 2, y: screenHeight / 2)
        addChild(cameraNode)
    }

    private func setupHUD() {
        // Score background pill
        let hudBg = SKShapeNode(rectOf: CGSize(width: 140, height: 44), cornerRadius: 22)
        hudBg.fillColor = Colors.hudBackground
        hudBg.strokeColor = .clear
        hudBg.position = CGPoint(x: 0, y: screenHeight / 2 - 50)
        hudBg.zPosition = 100
        cameraNode.addChild(hudBg)

        scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        scoreLabel.fontSize = 22
        scoreLabel.fontColor = Colors.scoreText
        scoreLabel.verticalAlignmentMode = .center
        scoreLabel.position = CGPoint(x: 0, y: screenHeight / 2 - 50)
        scoreLabel.zPosition = 101
        scoreLabel.text = "0"
        cameraNode.addChild(scoreLabel)

        altitudeLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        altitudeLabel.fontSize = 13
        altitudeLabel.fontColor = UIColor(white: 1, alpha: 0.6)
        altitudeLabel.verticalAlignmentMode = .center
        altitudeLabel.position = CGPoint(x: 0, y: screenHeight / 2 - 78)
        altitudeLabel.zPosition = 101
        altitudeLabel.text = "0 m"
        cameraNode.addChild(altitudeLabel)
    }

    private func setupMotion() {
        guard motionManager.isAccelerometerAvailable else { return }
        motionManager.accelerometerUpdateInterval = 1.0 / 60.0
        motionManager.startAccelerometerUpdates()
    }

    // MARK: - Platform generation

    private func generatePlatforms(upTo maxY: CGFloat) {
        while nextPlatformY < maxY {
            let progress = min(1.0, Double(score) / Double(GameConfig.gapScoreThreshold))
            let gap = GameConfig.baseGap + GameConfig.maxGapIncrease * CGFloat(progress)
            let platform = PlatformNode.spawn(atY: nextPlatformY, screenWidth: screenWidth, score: score)
            addChild(platform)
            platforms.append(platform)
            nextPlatformY += gap + CGFloat.random(in: -15...15)
        }
    }

    private func removeFallenPlatforms() {
        let cutoff = cameraNode.position.y - screenHeight
        platforms = platforms.filter { platform in
            if platform.position.y < cutoff {
                platform.removeFromParent()
                return false
            }
            return true
        }
    }

    // MARK: - Update loop

    override func update(_ currentTime: TimeInterval) {
        guard !gameOver else { return }

        let dt = lastUpdateTime == 0 ? 0 : min(currentTime - lastUpdateTime, 0.05)
        lastUpdateTime = currentTime

        applyTiltInput()
        wrapPlayerHorizontally()
        updateCamera()
        updateScore()
        generatePlatforms(upTo: cameraNode.position.y + screenHeight * 1.2)
        removeFallenPlatforms()
        platforms.forEach { $0.update(dt: dt) }
        updateBackground()
        checkGameOver()
    }

    private func applyTiltInput() {
        var dx: CGFloat = 0
        if let data = motionManager.accelerometerData {
            dx = CGFloat(data.acceleration.x) * GameConfig.playerMoveSpeed
        }
        player.move(dx: dx)
    }

    private func wrapPlayerHorizontally() {
        if player.position.x < -player.size.width / 2 {
            player.position.x = screenWidth + player.size.width / 2
        } else if player.position.x > screenWidth + player.size.width / 2 {
            player.position.x = -player.size.width / 2
        }
    }

    private func updateCamera() {
        if player.position.y > maxPlayerY {
            maxPlayerY = player.position.y
        }
        let targetY = max(maxPlayerY, screenHeight / 2)
        let smoothed = cameraNode.position.y + (targetY - cameraNode.position.y) * 0.12
        cameraNode.position.y = smoothed
    }

    private func updateScore() {
        let altitude = max(0, Int((maxPlayerY - 200) / 6))
        if altitude > score {
            score = altitude
            scoreLabel.text = "\(score)"
            altitudeLabel.text = "\(score / 10) m"
            // Pulse on milestone
            if score % 500 == 0 && score > 0 {
                let pulse = SKAction.sequence([
                    SKAction.scale(to: 1.4, duration: 0.1),
                    SKAction.scale(to: 1.0, duration: 0.1)
                ])
                scoreLabel.run(pulse)
            }
        }
    }

    private func updateBackground() {
        let progress = min(1.0, maxPlayerY / (screenHeight * 30))
        let r = CGFloat(0.05)
        let g = CGFloat(0.05) * (1 - progress)
        let b = CGFloat(0.20 - progress * 0.18)
        backgroundColor = UIColor(red: r, green: g, blue: b, alpha: 1)
    }

    private func checkGameOver() {
        let deathLine = cameraNode.position.y - screenHeight / 2 - 80
        if player.position.y < deathLine {
            triggerGameOver()
        }
    }

    // MARK: - Game Over

    private func triggerGameOver() {
        guard !gameOver else { return }
        gameOver = true
        motionManager.stopAccelerometerUpdates()

        // Death flash
        let flash = SKSpriteNode(color: .white, size: CGSize(width: screenWidth, height: screenHeight * 80))
        flash.position = CGPoint(x: screenWidth / 2, y: maxPlayerY)
        flash.zPosition = 50
        flash.alpha = 0
        addChild(flash)
        flash.run(.sequence([.fadeIn(withDuration: 0.08), .fadeOut(withDuration: 0.25), .removeFromParent()]))

        let finalScore = score
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self else { return }
            let gameOverScene = GameOverScene(size: self.size, score: finalScore)
            gameOverScene.scaleMode = .aspectFill
            self.view?.presentScene(gameOverScene, transition: .crossFade(withDuration: 0.5))
        }
    }

    // MARK: - Collision detection

    func didBegin(_ contact: SKPhysicsContact) {
        guard !gameOver else { return }

        let bodyA = contact.bodyA
        let bodyB = contact.bodyB

        let playerBody = bodyA.categoryBitMask == PhysicsCategory.player ? bodyA : bodyB
        let otherBody  = bodyA.categoryBitMask == PhysicsCategory.player ? bodyB : bodyA

        guard playerBody.categoryBitMask == PhysicsCategory.player else { return }
        guard let playerVelocityDy = playerBody.velocity.dy as CGFloat?,
              playerVelocityDy < 0 else { return }

        if otherBody.categoryBitMask == PhysicsCategory.platform {
            guard let platform = otherBody.node as? PlatformNode else { return }
            // Only bounce from the top surface
            let contactY = contact.contactPoint.y
            let platformTop = platform.position.y + platform.size.height / 2
            guard contactY >= platformTop - 8 else { return }

            if platform.platformType == .crumbling {
                platform.breakApart { }
            }
            player.jump()

        } else if otherBody.categoryBitMask == PhysicsCategory.spring {
            guard let spring = otherBody.node,
                  let platform = spring.parent as? PlatformNode else { return }
            platform.animateSpring()
            player.jump(multiplier: GameConfig.springMultiplier)
        }
    }

    // MARK: - Touch (fallback for simulator)

    private var leftPressed = false
    private var rightPressed = false

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let x = touch.location(in: view).x
            if x < (view?.bounds.midX ?? 200) { leftPressed = true }
            else { rightPressed = true }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        leftPressed = false
        rightPressed = false
    }
}
