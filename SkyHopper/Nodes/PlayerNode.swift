import SpriteKit
import UIKit

final class PlayerNode: SKSpriteNode {

    var isFacingRight = true
    private var blinkAction: SKAction?

    init() {
        let texture = PlayerNode.makeTexture(facingRight: true)
        super.init(texture: texture, color: .clear, size: CGSize(width: 52, height: 62))
        name = "player"
        zPosition = 10
        setupPhysics()
        startBlinking()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: - Physics

    private func setupPhysics() {
        // Collision box is just the feet area so landing feels accurate
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 38, height: 14),
                                    center: CGPoint(x: 0, y: -22))
        physicsBody?.categoryBitMask    = PhysicsCategory.player
        physicsBody?.contactTestBitMask = PhysicsCategory.platform | PhysicsCategory.spring
        physicsBody?.collisionBitMask   = PhysicsCategory.none
        physicsBody?.allowsRotation     = false
        physicsBody?.restitution        = 0
        physicsBody?.friction           = 0
        physicsBody?.linearDamping      = 0
    }

    // MARK: - Jump

    func jump(multiplier: CGFloat = 1.0) {
        physicsBody?.velocity = CGVector(dx: physicsBody?.velocity.dx ?? 0,
                                         dy: GameConfig.jumpVelocity * multiplier)
        spawnJumpParticles()
    }

    // MARK: - Horizontal movement

    func move(dx: CGFloat) {
        physicsBody?.velocity.dx = dx
        if dx > 10 && !isFacingRight {
            isFacingRight = true
            texture = PlayerNode.makeTexture(facingRight: true)
        } else if dx < -10 && isFacingRight {
            isFacingRight = false
            texture = PlayerNode.makeTexture(facingRight: false)
        }
    }

    // MARK: - Particles

    private func spawnJumpParticles() {
        let count = 6
        for i in 0..<count {
            let dot = SKShapeNode(circleOfRadius: 3)
            dot.fillColor = Colors.platformNormal
            dot.strokeColor = .clear
            dot.position = CGPoint(x: 0, y: -28)
            dot.zPosition = 9
            parent?.addChild(dot)

            let angle = CGFloat.pi + (CGFloat(i) / CGFloat(count)) * CGFloat.pi
            let speed: CGFloat = CGFloat.random(in: 80...160)
            let dx = cos(angle) * speed
            let dy = sin(angle) * speed * 0.5

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.4)
            let fade = SKAction.fadeOut(withDuration: 0.4)
            let scale = SKAction.scale(to: 0.1, duration: 0.4)
            dot.run(.sequence([.group([move, fade, scale]), .removeFromParent()]))
        }
    }

    // MARK: - Idle blink animation

    private func startBlinking() {
        let wait = SKAction.wait(forDuration: 2.5, withRange: 1.5)
        let squish = SKAction.scaleY(to: 0.15, duration: 0.05)
        let unsquish = SKAction.scaleY(to: 1.0, duration: 0.05)
        let blink = SKAction.sequence([squish, unsquish])
        run(.repeatForever(.sequence([wait, blink])))
    }

    // MARK: - Texture generation

    static func makeTexture(facingRight: Bool) -> SKTexture {
        let size = CGSize(width: 52, height: 62)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { _ in
            let body = UIColor(red: 0.22, green: 0.82, blue: 0.38, alpha: 1)
            let bodyPath = UIBezierPath(roundedRect: CGRect(x: 6, y: 4, width: 40, height: 44), cornerRadius: 14)
            body.setFill(); bodyPath.fill()

            // Highlights
            UIColor(white: 1, alpha: 0.18).setFill()
            UIBezierPath(roundedRect: CGRect(x: 10, y: 6, width: 16, height: 12), cornerRadius: 6).fill()

            // Eyes
            let eyeOffsetX: CGFloat = facingRight ? 0 : 0
            UIColor.white.setFill()
            UIBezierPath(ovalIn: CGRect(x: 10 + eyeOffsetX, y: 18, width: 13, height: 15)).fill()
            UIBezierPath(ovalIn: CGRect(x: 28 + eyeOffsetX, y: 18, width: 13, height: 15)).fill()

            UIColor(red: 0.10, green: 0.10, blue: 0.80, alpha: 1).setFill()
            let pupilDx: CGFloat = facingRight ? 2 : -1
            UIBezierPath(ovalIn: CGRect(x: 14 + eyeOffsetX + pupilDx, y: 21, width: 7, height: 9)).fill()
            UIBezierPath(ovalIn: CGRect(x: 32 + eyeOffsetX + pupilDx, y: 21, width: 7, height: 9)).fill()

            // Pupils shine
            UIColor.white.setFill()
            UIBezierPath(ovalIn: CGRect(x: 17 + eyeOffsetX + pupilDx, y: 22, width: 3, height: 3)).fill()
            UIBezierPath(ovalIn: CGRect(x: 35 + eyeOffsetX + pupilDx, y: 22, width: 3, height: 3)).fill()

            // Mouth (smile)
            let mouthPath = UIBezierPath()
            mouthPath.move(to: CGPoint(x: 16, y: 36))
            mouthPath.addQuadCurve(to: CGPoint(x: 36, y: 36), controlPoint: CGPoint(x: 26, y: 43))
            UIColor(red: 0.10, green: 0.55, blue: 0.18, alpha: 1).setStroke()
            mouthPath.lineWidth = 2.5
            mouthPath.stroke()

            // Legs
            body.setFill()
            UIBezierPath(roundedRect: CGRect(x: 11, y: 44, width: 13, height: 16), cornerRadius: 5).fill()
            UIBezierPath(roundedRect: CGRect(x: 28, y: 44, width: 13, height: 16), cornerRadius: 5).fill()

            // Feet
            UIColor(red: 0.85, green: 0.55, blue: 0.12, alpha: 1).setFill()
            UIBezierPath(roundedRect: CGRect(x: facingRight ? 8 : 9, y: 55, width: 18, height: 7), cornerRadius: 3).fill()
            UIBezierPath(roundedRect: CGRect(x: facingRight ? 27 : 26, y: 55, width: 18, height: 7), cornerRadius: 3).fill()
        }
        return SKTexture(image: img)
    }
}
