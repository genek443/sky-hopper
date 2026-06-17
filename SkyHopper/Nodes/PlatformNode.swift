import SpriteKit

enum PlatformType {
    case normal
    case moving
    case crumbling
}

final class PlatformNode: SKSpriteNode {

    let platformType: PlatformType
    private(set) var hasBroken = false
    private var moveDirection: CGFloat = 1
    private let moveSpeed: CGFloat = 90
    private var boundLeft: CGFloat = 0
    private var boundRight: CGFloat = 0

    // Spring child node
    private(set) var hasSpring: Bool = false

    private init(type: PlatformType, size: CGSize) {
        self.platformType = type
        super.init(texture: PlatformNode.makeTexture(type: type, size: size), color: .clear, size: size)
        setupPhysics()
        name = "platform"
        zPosition = 5
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Factory

    static func spawn(atY y: CGFloat, screenWidth: CGFloat, score: Int) -> PlatformNode {
        let w = GameConfig.platformWidth
        let h = GameConfig.platformHeight
        let size = CGSize(width: w, height: h)

        var type: PlatformType = .normal
        let rand = Double.random(in: 0...1)
        let movingThreshold = GameConfig.movingPlatformChance
        let crumbleThreshold = movingThreshold + GameConfig.crumblingPlatformChance

        if score > 500 && rand < movingThreshold {
            type = .moving
        } else if score > 1200 && rand < crumbleThreshold {
            type = .crumbling
        }

        let platform = PlatformNode(type: type, size: size)
        let margin = w / 2 + 8
        let x = CGFloat.random(in: margin...(screenWidth - margin))
        platform.position = CGPoint(x: x, y: y)

        if type == .moving {
            platform.boundLeft = margin
            platform.boundRight = screenWidth - margin
            platform.moveDirection = Bool.random() ? 1 : -1
        }

        if Double.random(in: 0...1) < GameConfig.springChance {
            platform.addSpring()
        }

        return platform
    }

    // MARK: - Physics

    private func setupPhysics() {
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic          = false
        physicsBody?.categoryBitMask    = PhysicsCategory.platform
        physicsBody?.contactTestBitMask = PhysicsCategory.player
        physicsBody?.collisionBitMask   = PhysicsCategory.none
        physicsBody?.friction           = 0
    }

    // MARK: - Update (called from GameScene)

    func update(dt: TimeInterval) {
        guard platformType == .moving else { return }
        let dx = moveDirection * moveSpeed * CGFloat(dt)
        position.x += dx
        if position.x >= boundRight { moveDirection = -1 }
        if position.x <= boundLeft  { moveDirection =  1 }
    }

    // MARK: - Break animation

    func breakApart(completion: @escaping () -> Void) {
        guard !hasBroken else { return }
        hasBroken = true
        physicsBody = nil

        let fadeOut = SKAction.fadeOut(withDuration: 0.18)
        let scaleDown = SKAction.scale(to: 0.1, duration: 0.18)
        run(.sequence([.group([fadeOut, scaleDown]), .removeFromParent()])) {
            completion()
        }
    }

    // MARK: - Spring

    private func addSpring() {
        hasSpring = true
        let springSize = CGSize(width: 18, height: 18)
        let spring = SKSpriteNode(texture: PlatformNode.makeSpringTexture(size: springSize),
                                  color: .clear, size: springSize)
        spring.name = "spring"
        spring.position = CGPoint(x: 0, y: size.height / 2 + springSize.height / 2)
        spring.zPosition = 6
        spring.physicsBody = SKPhysicsBody(rectangleOf: springSize)
        spring.physicsBody?.isDynamic = false
        spring.physicsBody?.categoryBitMask = PhysicsCategory.spring
        spring.physicsBody?.contactTestBitMask = PhysicsCategory.player
        spring.physicsBody?.collisionBitMask = PhysicsCategory.none
        addChild(spring)

        // Idle bounce
        let up = SKAction.moveBy(x: 0, y: 3, duration: 0.4)
        up.timingMode = .easeInEaseOut
        spring.run(.repeatForever(.sequence([up, up.reversed()])))
    }

    func animateSpring() {
        guard let spring = childNode(withName: "spring") else { return }
        let squish = SKAction.scaleY(to: 0.2, duration: 0.06)
        let pop    = SKAction.scaleY(to: 1.3, duration: 0.08)
        let back   = SKAction.scaleY(to: 1.0, duration: 0.08)
        spring.run(.sequence([squish, pop, back]))
    }

    // MARK: - Texture generation

    static func makeTexture(type: PlatformType, size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { _ in
            let color: UIColor
            switch type {
            case .normal:   color = Colors.platformNormal
            case .moving:   color = Colors.platformMoving
            case .crumbling: color = Colors.platformCrumble
            }
            color.setFill()
            UIBezierPath(roundedRect: CGRect(origin: .zero, size: size), cornerRadius: size.height / 2).fill()

            // Top highlight
            UIColor(white: 1, alpha: 0.35).setFill()
            UIBezierPath(roundedRect: CGRect(x: 4, y: 2, width: size.width - 8, height: size.height * 0.4),
                         cornerRadius: (size.height * 0.4) / 2).fill()

            // Bottom shadow
            UIColor(white: 0, alpha: 0.25).setFill()
            UIBezierPath(roundedRect: CGRect(x: 2, y: size.height * 0.6, width: size.width - 4, height: size.height * 0.35),
                         cornerRadius: (size.height * 0.35) / 2).fill()

            // Moving platform: arrows
            if type == .moving {
                UIColor(white: 1, alpha: 0.6).setFill()
                let arrowPath = UIBezierPath()
                arrowPath.move(to: CGPoint(x: 10, y: size.height / 2))
                arrowPath.addLine(to: CGPoint(x: 18, y: 4))
                arrowPath.addLine(to: CGPoint(x: 18, y: size.height - 4))
                arrowPath.close()
                arrowPath.fill()
                let arrowPath2 = UIBezierPath()
                arrowPath2.move(to: CGPoint(x: size.width - 10, y: size.height / 2))
                arrowPath2.addLine(to: CGPoint(x: size.width - 18, y: 4))
                arrowPath2.addLine(to: CGPoint(x: size.width - 18, y: size.height - 4))
                arrowPath2.close()
                arrowPath2.fill()
            }

            // Crumbling: crack lines
            if type == .crumbling {
                UIColor(white: 0, alpha: 0.3).setStroke()
                let crack = UIBezierPath()
                crack.move(to: CGPoint(x: size.width * 0.35, y: 0))
                crack.addLine(to: CGPoint(x: size.width * 0.45, y: size.height * 0.6))
                crack.addLine(to: CGPoint(x: size.width * 0.38, y: size.height))
                crack.lineWidth = 1.5
                crack.stroke()
                let crack2 = UIBezierPath()
                crack2.move(to: CGPoint(x: size.width * 0.65, y: 0))
                crack2.addLine(to: CGPoint(x: size.width * 0.58, y: size.height * 0.5))
                crack2.addLine(to: CGPoint(x: size.width * 0.63, y: size.height))
                crack2.lineWidth = 1.5
                crack2.stroke()
            }
        }
        return SKTexture(image: img)
    }

    static func makeSpringTexture(size: CGSize) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { _ in
            Colors.spring.setFill()
            let path = UIBezierPath()
            path.move(to: CGPoint(x: 3, y: size.height))
            path.addLine(to: CGPoint(x: size.width - 3, y: size.height))
            path.addLine(to: CGPoint(x: size.width - 3, y: size.height * 0.6))
            path.addLine(to: CGPoint(x: size.width * 0.7, y: size.height * 0.6))
            path.addLine(to: CGPoint(x: size.width * 0.7, y: size.height * 0.4))
            path.addLine(to: CGPoint(x: size.width * 0.3, y: size.height * 0.4))
            path.addLine(to: CGPoint(x: size.width * 0.3, y: size.height * 0.6))
            path.addLine(to: CGPoint(x: 3, y: size.height * 0.6))
            path.close()
            path.fill()

            // Top cap
            UIColor(red: 1.0, green: 0.95, blue: 0.3, alpha: 1).setFill()
            UIBezierPath(roundedRect: CGRect(x: size.width * 0.2, y: 0,
                                             width: size.width * 0.6, height: size.height * 0.42),
                         cornerRadius: 4).fill()
        }
        return SKTexture(image: img)
    }
}
