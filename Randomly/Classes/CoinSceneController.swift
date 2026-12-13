import CoreGraphics
import SceneKit
import SwiftUI
import UIKit

final class CoinSceneController: NSObject, ObservableObject {

    enum CoinSide: Equatable {
        case heads
        case tails
    }

    let scene = SCNScene()
    let cameraNode = SCNNode()

    @Published private(set) var landedSide: CoinSide?
    @Published private(set) var isFlipping: Bool = false

    private let coinContainer = SCNNode()
    private let keyLightNode = SCNNode()
    private let fillLightNode = SCNNode()
    private let ambientLightNode = SCNNode()
    private let floorVisualNode = SCNNode()
    private let wallLeft = SCNNode()
    private let wallRight = SCNNode()
    private let wallTop = SCNNode()
    private let wallBottom = SCNNode()
    private let ceiling = SCNNode()

    private var playHalfX: Float = 2.4
    private var playMinZ: Float = -4.0
    private var playMaxZ: Float = 3.2
    private var lastViewportSize: CGSize = .zero

    private let rigidHaptic = UIImpactFeedbackGenerator(style: .rigid)
    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let hapticLock = NSLock()
    private var lastHapticTime: TimeInterval = 0
    private var lastFlipTime: TimeInterval = 0
    private var hasReportedResult: Bool = true
    private var flipGeneration: Int = 0

    override init() {
        super.init()
        configurePhysicsWorld()
        configureCamera()
        configureLighting()
        configureArena()
        scene.rootNode.addChildNode(coinContainer)
        updateAppearance(isDark: UITraitCollection.current.userInterfaceStyle == .dark)
        placeRestingCoin()
    }

    func updateAppearance(isDark: Bool) {
        let traits = UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
        let bgColor = isDark ? UIColor.secondarySystemBackground : UIColor.systemGroupedBackground
        scene.background.contents = bgColor.resolvedColor(with: traits)
        keyLightNode.light?.shadowColor = UIColor.black.withAlphaComponent(isDark ? 0.58 : 0.28)
        keyLightNode.light?.intensity = isDark ? 1200 : 1350
        fillLightNode.light?.intensity = isDark ? 420 : 480
        ambientLightNode.light?.intensity = isDark ? 260 : 340
        scene.lightingEnvironment.intensity = isDark ? 1.05 : 1.15
    }

    func updateBounds(for viewportSize: CGSize) {
        guard viewportSize.width > 10, viewportSize.height > 10 else { return }
        if abs(viewportSize.width - lastViewportSize.width) < 1,
           abs(viewportSize.height - lastViewportSize.height) < 1 {
            return
        }
        lastViewportSize = viewportSize

        let aspect = Float(viewportSize.width / viewportSize.height)
        let halfFov = Float(17.0 * .pi / 180.0)
        let camY = cameraNode.position.y
        let camZ = cameraNode.position.z
        let elevation = atan2f(camY, camZ)

        let topAngle = max(0.30, elevation - halfFov * 0.65)
        let bottomAngle = min(1.42, elevation + halfFov * 0.55)
        let farZ = camZ - camY / tanf(topAngle)
        let nearZ = camZ - camY / tanf(bottomAngle)

        let nearDistance = hypotf(camY, camZ - nearZ)
        let halfVisibleX = nearDistance * tanf(halfFov) * aspect

        playHalfX = max(2.0, min(halfVisibleX * 0.85, 5.5))
        playMinZ = max(-5.5, min(-2.4, farZ))
        playMaxZ = max(2.0, min(4.2, nearZ))

        layoutWalls()
    }

    func flip(flickVelocity: CGVector? = nil) {
        lastFlipTime = CACurrentMediaTime()
        flipGeneration += 1
        hasReportedResult = false
        isFlipping = true
        landedSide = nil
        clearCoin()

        DispatchQueue.main.async { [weak self] in
            self?.rigidHaptic.prepare()
            self?.lightHaptic.prepare()
            self?.lightHaptic.impactOccurred(intensity: 0.55)
        }

        let coin = CoinGeometry.makeCoinNode()
        let startFlip: Float = Bool.random() ? 0 : .pi
        let startYaw = Float.random(in: 0..<(2 * .pi))
        coin.eulerAngles = SCNVector3(startFlip, startYaw, 0)
        coin.position = SCNVector3(
            Float.random(in: -0.35...0.35),
            1.1,
            Float.random(in: 0.2...0.8)
        )
        coinContainer.addChildNode(coin)

        if let body = coin.physicsBody {
            var velX = Float.random(in: -1.1...1.1)
            var velZ = Float.random(in: -1.8...(-0.2))
            var velY = Float.random(in: 17.5...20.5)

            if let flick = flickVelocity {
                let speed = hypot(flick.dx, flick.dy)
                if speed > 100 {
                    velX = clamp(Float(flick.dx / 280.0), min: -2.8, max: 2.8)
                    velZ = clamp(Float(flick.dy / 280.0), min: -3.2, max: 1.8)
                    velY = clamp(Float(16.5 + speed / 220.0), min: 17.0, max: 22.5)
                }
            }

            body.velocity = SCNVector3(velX, velY, velZ)

            // Rapid end-over-end flip spin around a slightly tilted horizontal axis
            let spinAngle = Float.random(in: 0..<(2 * .pi))
            let tiltY = Float.random(in: -0.20...0.20)
            let axisLen = sqrtf(1.0 + tiltY * tiltY)
            let spinSpeed = Float.random(in: 32.0...44.0)
            body.angularVelocity = SCNVector4(
                cosf(spinAngle) / axisLen,
                tiltY / axisLen,
                sinf(spinAngle) / axisLen,
                spinSpeed
            )
        }
    }

    // MARK: - Scene Setup
}

extension CoinSceneController: SCNSceneRendererDelegate, SCNPhysicsContactDelegate {

    func renderer(_ renderer: SCNSceneRenderer, didSimulatePhysicsAtTime time: TimeInterval) {
        let elapsed = CACurrentMediaTime() - lastFlipTime
        guard elapsed > 0.55 else { return }
        guard let coin = coinContainer.childNodes.first,
              let body = coin.physicsBody else { return }

        let pres = coin.presentation
        let localUp = pres.convertVector(SCNVector3(0, 1, 0), from: nil)
        let uprightness = abs(localUp.y)
        let onFloor = pres.position.y > 0.04 && pres.position.y < 0.55

        if body.isResting {
            if !hasReportedResult && onFloor && uprightness > 0.92 {
                reportSettledSide(isHeads: localUp.y >= 0)
            }
            return
        }

        let vel = body.velocity
        let linSpeed = sqrtf(vel.x * vel.x + vel.y * vel.y + vel.z * vel.z)
        let angSpeed = abs(body.angularVelocity.w)

        // Prevent balancing vertically on the rim
        if linSpeed < 0.3 && angSpeed < 0.5 && uprightness < 0.85 {
            let nudge: Float = Bool.random() ? 1.2 : -1.2
            body.applyTorque(SCNVector4(nudge, 0, 0.6, 1.0), asImpulse: true)
            return
        }

        // Damp Euler's-disk rim wobble promptly once the coin is down on the table
        if onFloor && abs(vel.y) < 1.8 {
            if uprightness > 0.96 && linSpeed < 0.2 && angSpeed < 0.8 {
                body.velocity = SCNVector3Zero
                body.angularVelocity = SCNVector4Zero
                body.damping = 0.98
                body.angularDamping = 0.98
                if !hasReportedResult {
                    reportSettledSide(isHeads: localUp.y >= 0)
                }
            } else {
                body.damping = max(body.damping, 0.55)
                body.angularDamping = max(body.angularDamping, 0.72)
            }
        }
    }

    private func reportSettledSide(isHeads: Bool) {
        hasReportedResult = true
        let side: CoinSide = isHeads ? .heads : .tails
        let generation = flipGeneration
        DispatchQueue.main.async { [weak self] in
            guard let self, self.flipGeneration == generation else { return }
            self.landedSide = side
            self.isFlipping = false
        }
    }

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        let impulse = Float(contact.collisionImpulse)
        guard impulse > 0.55 else { return }

        let now = CACurrentMediaTime()
        hapticLock.lock()
        let elapsed = now - lastHapticTime
        if elapsed < 0.04 {
            hapticLock.unlock()
            return
        }
        lastHapticTime = now
        hapticLock.unlock()

        let normalized = CGFloat(min(1.0, max(0.18, (impulse - 0.55) / 8.0)))
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if impulse > 2.8 {
                self.rigidHaptic.impactOccurred(intensity: normalized)
            } else {
                self.lightHaptic.impactOccurred(intensity: normalized * 0.75)
            }
        }
    }
}

private extension CoinSceneController {

    func placeRestingCoin() {
        clearCoin()
        let coin = CoinGeometry.makeCoinNode()
        coin.position = SCNVector3(0, Float(CoinGeometry.thickness * 0.5), 0)
        coin.eulerAngles = SCNVector3(0, 0.2, 0)
        coinContainer.addChildNode(coin)
    }

    func clearCoin() {
        for node in coinContainer.childNodes {
            node.removeFromParentNode()
        }
    }

    func configurePhysicsWorld() {
        scene.physicsWorld.gravity = SCNVector3(0, -48.0, 0)
        scene.physicsWorld.speed = 1.0
        scene.physicsWorld.timeStep = 1.0 / 120.0
        scene.physicsWorld.contactDelegate = self
    }

    func configureCamera() {
        let camera = SCNCamera()
        camera.usesOrthographicProjection = false
        camera.fieldOfView = 34.0
        camera.zNear = 0.5
        camera.zFar = 60.0
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 14.5, 8.8)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cameraNode)
    }

    func configureLighting() {
        scene.lightingEnvironment.contents = DiceGeometry.studioEnvironment
        scene.lightingEnvironment.intensity = 1.15

        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.color = UIColor(red: 1.0, green: 0.99, blue: 0.97, alpha: 1.0)
        keyLight.intensity = 1350
        keyLight.castsShadow = true
        keyLight.shadowMode = .forward
        keyLight.shadowRadius = 7.5
        keyLight.shadowSampleCount = 16
        keyLight.shadowMapSize = CGSize(width: 2048, height: 2048)
        keyLight.orthographicScale = 9.0
        keyLight.zNear = 1.0
        keyLight.zFar = 35.0
        keyLight.shadowColor = UIColor.black.withAlphaComponent(0.28)
        keyLightNode.light = keyLight
        keyLightNode.position = SCNVector3(-5.5, 14.0, 4.5)
        keyLightNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(keyLightNode)

        let fillLight = SCNLight()
        fillLight.type = .directional
        fillLight.color = UIColor(red: 0.92, green: 0.96, blue: 1.0, alpha: 1.0)
        fillLight.intensity = 480
        fillLight.castsShadow = false
        fillLightNode.light = fillLight
        fillLightNode.position = SCNVector3(6.5, 9.0, -4.5)
        fillLightNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(fillLightNode)

        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white
        ambientLight.intensity = 340
        ambientLightNode.light = ambientLight
        scene.rootNode.addChildNode(ambientLightNode)
    }

    func configureArena() {
        let floorPlane = SCNPlane(width: 40, height: 40)
        let shadowMaterial = SCNMaterial()
        shadowMaterial.lightingModel = .shadowOnly
        shadowMaterial.writesToDepthBuffer = true
        shadowMaterial.readsFromDepthBuffer = true
        floorPlane.materials = [shadowMaterial]

        floorVisualNode.geometry = floorPlane
        floorVisualNode.eulerAngles.x = -.pi / 2
        floorVisualNode.position = SCNVector3(0, 0, 0)
        scene.rootNode.addChildNode(floorVisualNode)

        let floorCollider = SCNNode()
        let floorBox = SCNBox(width: 40, height: 2, length: 40, chamferRadius: 0)
        let floorBody = SCNPhysicsBody(type: .static, shape: SCNPhysicsShape(geometry: floorBox, options: nil))
        floorBody.restitution = 0.20
        floorBody.friction = 0.68
        floorBody.rollingFriction = 0.08
        floorBody.categoryBitMask = CoinPhysicsCategory.floor
        floorBody.collisionBitMask = CoinPhysicsCategory.coin
        floorBody.contactTestBitMask = CoinPhysicsCategory.coin
        floorCollider.physicsBody = floorBody
        floorCollider.position = SCNVector3(0, -1.0, 0)
        scene.rootNode.addChildNode(floorCollider)

        for wall in [wallLeft, wallRight, wallTop, wallBottom, ceiling] {
            scene.rootNode.addChildNode(wall)
        }
        layoutWalls()
    }

    func layoutWalls() {
        let thickness: CGFloat = 4.0
        let height: CGFloat = 22.0
        let halfThick = Float(thickness * 0.5)
        let spanX = CGFloat(playHalfX * 2.0) + thickness * 2.0
        let spanZ = CGFloat(playMaxZ - playMinZ) + thickness * 2.0
        let centerZ = (playMinZ + playMaxZ) * 0.5

        configureWall(wallLeft, size: SCNVector3(Float(thickness), Float(height), Float(spanZ)),
                      position: SCNVector3(-playHalfX - halfThick, Float(height * 0.5), centerZ))
        configureWall(wallRight, size: SCNVector3(Float(thickness), Float(height), Float(spanZ)),
                      position: SCNVector3(playHalfX + halfThick, Float(height * 0.5), centerZ))
        configureWall(wallTop, size: SCNVector3(Float(spanX), Float(height), Float(thickness)),
                      position: SCNVector3(0, Float(height * 0.5), playMinZ - halfThick))
        configureWall(wallBottom, size: SCNVector3(Float(spanX), Float(height), Float(thickness)),
                      position: SCNVector3(0, Float(height * 0.5), playMaxZ + halfThick))
        configureWall(ceiling, size: SCNVector3(Float(spanX), Float(thickness), Float(spanZ)),
                      position: SCNVector3(0, 14.0, centerZ))
    }

    func configureWall(_ node: SCNNode, size: SCNVector3, position: SCNVector3) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0)
        let body = SCNPhysicsBody(type: .static, shape: SCNPhysicsShape(geometry: box, options: nil))
        body.restitution = 0.45
        body.friction = 0.35
        body.categoryBitMask = CoinPhysicsCategory.wall
        body.collisionBitMask = CoinPhysicsCategory.coin
        body.contactTestBitMask = CoinPhysicsCategory.coin
        node.physicsBody = body
        node.position = position
    }

    func clamp(_ value: Float, min minValue: Float, max maxValue: Float) -> Float {
        max(minValue, min(maxValue, value))
    }
}
