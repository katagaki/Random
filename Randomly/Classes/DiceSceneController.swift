import CoreGraphics
import SceneKit
import SwiftUI
import UIKit

final class DiceSceneController: NSObject, ObservableObject {

    let scene = SCNScene()
    let cameraNode = SCNNode()

    @Published private(set) var rolledValues: [Int] = []
    @Published private(set) var isRolling: Bool = false

    var total: Int { rolledValues.reduce(0, +) }

    private let diceContainer = SCNNode()
    private let keyLightNode = SCNNode(), fillLightNode = SCNNode(), ambientLightNode = SCNNode()
    private let floorVisualNode = SCNNode()
    private let wallLeft = SCNNode(), wallRight = SCNNode(), wallTop = SCNNode(), wallBottom = SCNNode()
    private let ceiling = SCNNode()

    private var playHalfX: Float = 2.6, playMinZ: Float = -4.2, playMaxZ: Float = 3.6
    private var lastViewportSize: CGSize = .zero

    private let rigidHaptic = UIImpactFeedbackGenerator(style: .rigid)
    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private let hapticLock = NSLock()
    private var lastHapticTime: TimeInterval = 0, lastRollTime: TimeInterval = 0
    private var hasReportedResult = true, rollGeneration = 0

    override init() {
        super.init()
        configurePhysicsWorld()
        configureCamera()
        configureLighting()
        configureArena()
        scene.rootNode.addChildNode(diceContainer)
        updateAppearance(isDark: UITraitCollection.current.userInterfaceStyle == .dark)
    }

    func updateAppearance(isDark: Bool) {
        let traits = UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
        let bgColor = isDark ? UIColor.secondarySystemBackground : UIColor.systemGroupedBackground
        scene.background.contents = bgColor.resolvedColor(with: traits)
        keyLightNode.light?.shadowColor = UIColor.black.withAlphaComponent(isDark ? 0.58 : 0.28)
        keyLightNode.light?.intensity = isDark ? 1050 : 1200
        fillLightNode.light?.intensity = isDark ? 320 : 380
        ambientLightNode.light?.intensity = isDark ? 240 : 320
        scene.lightingEnvironment.intensity = isDark ? 0.78 : 0.9
    }

    func updateBounds(for viewportSize: CGSize) {
        guard viewportSize.width > 10, viewportSize.height > 10 else { return }
        if abs(viewportSize.width - lastViewportSize.width) < 1,
           abs(viewportSize.height - lastViewportSize.height) < 1 { return }
        lastViewportSize = viewportSize
        let aspect = Float(viewportSize.width / viewportSize.height), halfFov = Float(17.0 * .pi / 180.0)
        let camY = cameraNode.position.y, camZ = cameraNode.position.z, elevation = atan2f(camY, camZ)
        let topAngle = max(0.28, elevation - halfFov * 0.68), bottomAngle = min(1.42, elevation + halfFov * 0.58)
        let farZ = camZ - camY / tanf(topAngle), nearZ = camZ - camY / tanf(bottomAngle)
        let halfVisibleX = hypotf(camY, camZ - nearZ) * tanf(halfFov) * aspect
        playHalfX = max(2.1, min(halfVisibleX * 0.88, 6.2))
        playMinZ = max(-6.2, min(-2.8, farZ))
        playMaxZ = max(2.2, min(4.8, nearZ))
        layoutWalls()
    }

    func clearDice() {
        diceContainer.childNodes.forEach { $0.removeFromParentNode() }
    }

    func roll(count: Int, flickVelocity: CGVector? = nil) {
        let clampedCount = max(1, min(count, 5))
        lastRollTime = CACurrentMediaTime()
        rollGeneration += 1
        hasReportedResult = false
        isRolling = true
        rolledValues = []
        clearDice()

        DispatchQueue.main.async { [weak self] in
            self?.rigidHaptic.prepare()
            self?.lightHaptic.prepare()
            self?.lightHaptic.impactOccurred(intensity: 0.45)
        }

        let launch = throwVectors(flickVelocity: flickVelocity)
        let offsets = spawnOffsets(count: clampedCount)

        for index in 0..<clampedCount {
            let die = DiceGeometry.makeDieNode()
            let offset = offsets[index]
            let spawnX = clamp(launch.originX + offset.offsetX, min: -playHalfX + 0.9, max: playHalfX - 0.9)
            let spawnZ = clamp(launch.originZ + offset.offsetZ, min: playMinZ + 0.9, max: playMaxZ - 0.9)
            let spawnY: Float = 2.6 + Float(index) * 0.35 + Float.random(in: -0.12...0.12)
            die.position = SCNVector3(spawnX, spawnY, spawnZ)
            die.orientation = randomUniformQuaternion()
            diceContainer.addChildNode(die)
            if let body = die.physicsBody {
                body.velocity = SCNVector3(
                    launch.baseVelX + Float.random(in: -2.2...2.2),
                    Float.random(in: 1.6...3.8),
                    launch.baseVelZ + Float.random(in: -2.2...2.2)
                )
                body.angularVelocity = randomAngularVelocity()
            }
        }
    }
}

private extension DiceSceneController {

    func configurePhysicsWorld() {
        scene.physicsWorld.gravity = SCNVector3(0, -32.0, 0)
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
        cameraNode.position = SCNVector3(0, 16.5, 10.5)
        cameraNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(cameraNode)
    }

    func configureLighting() {
        scene.lightingEnvironment.contents = DiceGeometry.studioEnvironment
        scene.lightingEnvironment.intensity = 0.9

        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.color = UIColor(red: 1.0, green: 0.985, blue: 0.96, alpha: 1.0)
        keyLight.intensity = 1200
        keyLight.castsShadow = true
        keyLight.shadowMode = .forward
        keyLight.shadowRadius = 8.0
        keyLight.shadowSampleCount = 16
        keyLight.shadowMapSize = CGSize(width: 2048, height: 2048)
        keyLight.orthographicScale = 10.0
        keyLight.zNear = 1.0
        keyLight.zFar = 35.0
        keyLight.shadowColor = UIColor.black.withAlphaComponent(0.28)
        keyLightNode.light = keyLight
        keyLightNode.position = SCNVector3(-6.0, 14.0, 5.0)
        keyLightNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(keyLightNode)

        let fillLight = SCNLight()
        fillLight.type = .directional
        fillLight.color = UIColor(red: 0.92, green: 0.95, blue: 1.0, alpha: 1.0)
        fillLight.intensity = 380
        fillLight.castsShadow = false
        fillLightNode.light = fillLight
        fillLightNode.position = SCNVector3(6.0, 10.0, -5.0)
        fillLightNode.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(fillLightNode)

        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white
        ambientLight.intensity = 320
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
        floorBody.restitution = 0.28
        floorBody.friction = 0.65
        floorBody.rollingFriction = 0.08
        floorBody.categoryBitMask = DicePhysicsCategory.floor
        floorBody.collisionBitMask = DicePhysicsCategory.die
        floorBody.contactTestBitMask = DicePhysicsCategory.die
        floorCollider.physicsBody = floorBody
        floorCollider.position = SCNVector3(0, -1.0, 0)
        scene.rootNode.addChildNode(floorCollider)

        for wall in [wallLeft, wallRight, wallTop, wallBottom, ceiling] { scene.rootNode.addChildNode(wall) }
        layoutWalls()
    }

    func layoutWalls() {
        let thick: CGFloat = 4.0
        let height: CGFloat = 18.0
        let halfThick = Float(thick * 0.5)
        let spanX = CGFloat(playHalfX * 2.0) + thick * 2.0
        let spanZ = CGFloat(playMaxZ - playMinZ) + thick * 2.0
        let centerZ = (playMinZ + playMaxZ) * 0.5
        let halfH = Float(height * 0.5)

        configureWall(wallLeft, size: SCNVector3(Float(thick), Float(height), Float(spanZ)),
                      position: SCNVector3(-playHalfX - halfThick, halfH, centerZ))
        configureWall(wallRight, size: SCNVector3(Float(thick), Float(height), Float(spanZ)),
                      position: SCNVector3(playHalfX + halfThick, halfH, centerZ))
        configureWall(wallTop, size: SCNVector3(Float(spanX), Float(height), Float(thick)),
                      position: SCNVector3(0, halfH, playMinZ - halfThick))
        configureWall(wallBottom, size: SCNVector3(Float(spanX), Float(height), Float(thick)),
                      position: SCNVector3(0, halfH, playMaxZ + halfThick))
        configureWall(ceiling, size: SCNVector3(Float(spanX), Float(thick), Float(spanZ)),
                      position: SCNVector3(0, 12.0, centerZ))
    }

    func configureWall(_ node: SCNNode, size: SCNVector3, position: SCNVector3) {
        let box = SCNBox(width: CGFloat(size.x), height: CGFloat(size.y), length: CGFloat(size.z), chamferRadius: 0)
        let body = SCNPhysicsBody(type: .static, shape: SCNPhysicsShape(geometry: box, options: nil))
        body.restitution = 0.45
        body.friction = 0.35
        body.categoryBitMask = DicePhysicsCategory.wall
        body.collisionBitMask = DicePhysicsCategory.die
        body.contactTestBitMask = DicePhysicsCategory.die
        node.physicsBody = body
        node.position = position
    }

    struct LaunchParameters { let originX, originZ, baseVelX, baseVelZ: Float }
    struct SpawnOffset { let offsetX, offsetZ: Float }

    func throwVectors(flickVelocity: CGVector?) -> LaunchParameters {
        let centerZ = (playMinZ + playMaxZ) * 0.5

        if let flick = flickVelocity {
            let speed = hypot(flick.dx, flick.dy)
            if speed > 80 {
                let dirX = Float(flick.dx / speed)
                let dirZ = Float(flick.dy / speed)
                let clampedSpeed = Float(min(max(speed / 120.0, 5.5), 14.0))
                let originX = clamp(-dirX * playHalfX * 0.65, min: -playHalfX + 1.0, max: playHalfX - 1.0)
                let originZ = clamp(
                    centerZ - dirZ * (playMaxZ - playMinZ) * 0.32,
                    min: playMinZ + 1.0, max: playMaxZ - 1.0
                )
                return LaunchParameters(
                    originX: originX, originZ: originZ,
                    baseVelX: dirX * clampedSpeed, baseVelZ: dirZ * clampedSpeed
                )
            }
        }

        let originX = Float.random(in: -playHalfX * 0.52...playHalfX * 0.52)
        let originZ = playMaxZ - 1.05
        let targetX = Float.random(in: -playHalfX * 0.35...playHalfX * 0.35)
        let targetZ = centerZ - Float.random(in: 0.4...1.6)
        let deltaX = targetX - originX
        let deltaZ = targetZ - originZ
        let len = max(0.01, hypotf(deltaX, deltaZ))
        let speed = Float.random(in: 7.5...11.5)
        return LaunchParameters(
            originX: originX, originZ: originZ,
            baseVelX: (deltaX / len) * speed, baseVelZ: (deltaZ / len) * speed
        )
    }

    func spawnOffsets(count: Int) -> [SpawnOffset] {
        let step: Float = 1.48
        switch count {
        case 1: return [SpawnOffset(offsetX: 0, offsetZ: 0)]
        case 2: return [SpawnOffset(offsetX: -step * 0.52, offsetZ: 0), SpawnOffset(offsetX: step * 0.52, offsetZ: 0.2)]
        case 3:
            return [SpawnOffset(offsetX: -step * 0.6, offsetZ: 0.25), SpawnOffset(offsetX: step * 0.6, offsetZ: 0.25),
                    SpawnOffset(offsetX: 0, offsetZ: -step * 0.55)]
        case 4:
            return [SpawnOffset(offsetX: -step * 0.52, offsetZ: -step * 0.5),
                    SpawnOffset(offsetX: step * 0.52, offsetZ: -step * 0.5),
                    SpawnOffset(offsetX: -step * 0.52, offsetZ: step * 0.5),
                    SpawnOffset(offsetX: step * 0.52, offsetZ: step * 0.5)]
        default:
            return [SpawnOffset(offsetX: -step * 0.72, offsetZ: -step * 0.55),
                    SpawnOffset(offsetX: step * 0.72, offsetZ: -step * 0.55),
                    SpawnOffset(offsetX: 0, offsetZ: 0),
                    SpawnOffset(offsetX: -step * 0.72, offsetZ: step * 0.55),
                    SpawnOffset(offsetX: step * 0.72, offsetZ: step * 0.55)]
        }
    }

    func randomUniformQuaternion() -> SCNQuaternion {
        let sample1 = Float.random(in: 0..<1)
        let angle1 = Float.random(in: 0..<(2 * .pi)), angle2 = Float.random(in: 0..<(2 * .pi))
        let root1 = sqrtf(1 - sample1), root2 = sqrtf(sample1)
        return SCNQuaternion(root1 * sinf(angle1), root1 * cosf(angle1), root2 * sinf(angle2), root2 * cosf(angle2))
    }

    func randomAngularVelocity() -> SCNVector4 {
        let axisZ = Float.random(in: -1...1), theta = Float.random(in: 0..<(2 * .pi))
        let radial = sqrtf(max(0, 1 - axisZ * axisZ)), speed = Float.random(in: 14.0...25.0)
        return SCNVector4(radial * cosf(theta), axisZ, radial * sinf(theta), speed)
    }

    func clamp(_ value: Float, min minValue: Float, max maxValue: Float) -> Float {
        max(minValue, min(maxValue, value))
    }
}

extension DiceSceneController: SCNSceneRendererDelegate, SCNPhysicsContactDelegate {

    func renderer(_ renderer: SCNSceneRenderer, didSimulatePhysicsAtTime time: TimeInterval) {
        guard CACurrentMediaTime() - lastRollTime > 0.35 else { return }
        let dice = diceContainer.childNodes
        guard !dice.isEmpty else { return }

        var allSettled = true
        for die in dice where !updateDiePhysics(die) {
            allSettled = false
        }
        guard allSettled, !hasReportedResult else { return }

        hasReportedResult = true
        let values = dice.map { DiceGeometry.topFaceValue(for: $0.presentation) }
        let generation = rollGeneration
        DispatchQueue.main.async { [weak self] in
            guard let self, self.rollGeneration == generation else { return }
            self.rolledValues = values
            self.isRolling = false
        }
    }

    private func updateDiePhysics(_ die: SCNNode) -> Bool {
        guard let body = die.physicsBody else { return false }
        let pres = die.presentation
        let transform = pres.worldTransform
        let uprightness = max(abs(transform.m12), max(abs(transform.m22), abs(transform.m32)))
        let onFloor = pres.position.y > 0.3 && pres.position.y < 0.75
        if body.isResting {
            return onFloor && uprightness > 0.92
        }
        let vel = body.velocity
        let linSpeed = sqrtf(vel.x * vel.x + vel.y * vel.y + vel.z * vel.z)
        let angSpeed = abs(body.angularVelocity.w)

        if linSpeed < 0.25 && angSpeed < 0.4 && (uprightness < 0.95 || pres.position.y > 0.72) {
            let dirX: Float = pres.position.x > 0 ? -1.4 : 1.4
            let dirZ: Float = pres.position.z > 0 ? -1.4 : 1.4
            body.applyForce(SCNVector3(dirX, 0.8, dirZ), asImpulse: true)
            body.applyTorque(SCNVector4(1, 0, 1, 0.6), asImpulse: true)
            return false
        }

        guard onFloor, uprightness > 0.96 else { return false }

        if linSpeed < 0.14 && angSpeed < 0.25 {
            body.velocity = SCNVector3Zero
            body.angularVelocity = SCNVector4Zero
            body.damping = 0.96
            body.angularDamping = 0.98
            return true
        }
        if linSpeed < 0.45 && angSpeed < 0.9 {
            body.damping = 0.82
            body.angularDamping = 0.88
        }
        return false
    }

    func physicsWorld(_ world: SCNPhysicsWorld, didBegin contact: SCNPhysicsContact) {
        let impulse = Float(contact.collisionImpulse)
        guard impulse > 0.9 else { return }

        let now = CACurrentMediaTime()
        hapticLock.lock()
        guard now - lastHapticTime >= 0.045 else {
            hapticLock.unlock()
            return
        }
        lastHapticTime = now
        hapticLock.unlock()

        let maskA = contact.nodeA.physicsBody?.categoryBitMask ?? 0
        let maskB = contact.nodeB.physicsBody?.categoryBitMask ?? 0
        let isDieOnDie = (maskA == DicePhysicsCategory.die && maskB == DicePhysicsCategory.die)
        let normalized = CGFloat(min(1.0, max(0.18, (impulse - 0.9) / 11.0)))

        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            if isDieOnDie || impulse > 4.2 {
                self.rigidHaptic.impactOccurred(intensity: normalized)
            } else {
                self.lightHaptic.impactOccurred(intensity: normalized * 0.8)
            }
        }
    }
}
