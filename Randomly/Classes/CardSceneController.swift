import CoreGraphics
import SceneKit
import SwiftUI
import UIKit

final class CardSceneController: NSObject, ObservableObject {

    let scene = SCNScene()
    let cameraNode = SCNNode()

    private let cardsContainer = SCNNode()
    private let deckNode = CardGeometry.makeDeckNode()
    private let keyLightNode = SCNNode()
    private let fillLightNode = SCNNode()
    private let ambientLightNode = SCNNode()
    private let floorVisualNode = SCNNode()

    private let lightHaptic = UIImpactFeedbackGenerator(style: .light)
    private var viewportAspect: Float = 0.46
    private var currentCards: [PlayingCard] = []
    private var dealGeneration: Int = 0

    override init() {
        super.init()
        configureCamera()
        configureLighting()
        configureArena()
        configureDeck()
        scene.rootNode.addChildNode(cardsContainer)
        updateAppearance(isDark: UITraitCollection.current.userInterfaceStyle == .dark)
    }

    func updateAppearance(isDark: Bool) {
        let traits = UITraitCollection(userInterfaceStyle: isDark ? .dark : .light)
        let bgColor = isDark ? UIColor.secondarySystemBackground : UIColor.systemGroupedBackground
        scene.background.contents = bgColor.resolvedColor(with: traits)
        keyLightNode.light?.shadowColor = UIColor.black.withAlphaComponent(isDark ? 0.65 : 0.28)
        keyLightNode.light?.intensity = isDark ? 620 : 720
        fillLightNode.light?.intensity = isDark ? 160 : 210
        ambientLightNode.light?.intensity = isDark ? 120 : 180
        scene.lightingEnvironment.intensity = isDark ? 0.32 : 0.42
    }

    func updateViewport(size: CGSize) {
        guard size.width > 10, size.height > 10 else { return }
        let newAspect = Float(size.width / size.height)
        if abs(newAspect - viewportAspect) < 0.02 { return }
        viewportAspect = newAspect
        positionDeck()
        if !currentCards.isEmpty {
            relayoutCurrentCards()
        }
    }

    func deal(cards: [PlayingCard]) {
        currentCards = cards
        dealGeneration += 1
        let generation = dealGeneration
        let hadExisting = sweepExistingCards()

        let slots = cardSlots(for: cards.count)
        let baseDelay = hadExisting ? 0.14 : 0.02

        DispatchQueue.main.async { [weak self] in
            self?.lightHaptic.prepare()
        }

        for (index, card) in cards.enumerated() {
            animateDealtCard(
                card,
                index: index,
                slot: slots[index],
                startDelay: baseDelay + Double(index) * 0.09,
                generation: generation
            )
        }
    }

    private func sweepExistingCards() -> Bool {
        let oldNodes = cardsContainer.childNodes
        for (idx, oldNode) in oldNodes.enumerated() {
            let sweep = SCNAction.group([
                SCNAction.moveBy(x: 6.5, y: 0.6, z: -1.2, duration: 0.20),
                SCNAction.fadeOut(duration: 0.18)
            ])
            sweep.timingMode = .easeIn
            let delay = SCNAction.wait(duration: Double(idx) * 0.015)
            oldNode.runAction(SCNAction.sequence([delay, sweep, SCNAction.removeFromParentNode()]))
        }
        return !oldNodes.isEmpty
    }

    private func animateDealtCard(
        _ card: PlayingCard,
        index: Int,
        slot: CardSlot,
        startDelay: TimeInterval,
        generation: Int
    ) {
        let deckOrigin = SCNVector3(deckNode.position.x, deckNode.position.y + 0.24, deckNode.position.z)
        let cardNode = CardGeometry.makeCardNode(for: card)
        cardNode.position = deckOrigin
        cardNode.scale = SCNVector3(0.68, 0.68, 0.68)
        cardNode.eulerAngles = SCNVector3(.pi / 2, deckNode.eulerAngles.y, 0)
        cardNode.opacity = 0.0
        cardsContainer.addChildNode(cardNode)

        let flightDuration = 0.44
        let targetPos = SCNVector3(slot.posX, 0.032 + Float(index) * 0.008, slot.posZ)
        let startYaw = deckNode.eulerAngles.y

        let flyAndFlip = SCNAction.customAction(duration: flightDuration) { node, elapsed in
            let progress = Float(elapsed / CGFloat(flightDuration))
            let eased = 1.0 - powf(1.0 - progress, 3.0)
            let arcY = sinf(progress * .pi) * 2.1

            node.position = SCNVector3(
                deckOrigin.x + (targetPos.x - deckOrigin.x) * eased,
                deckOrigin.y + (targetPos.y - deckOrigin.y) * eased + arcY,
                deckOrigin.z + (targetPos.z - deckOrigin.z) * eased
            )
            let curScale = 0.68 + (slot.scale - 0.68) * eased
            node.scale = SCNVector3(curScale, curScale, curScale)

            let flipProgress = min(1.0, max(0.0, (progress - 0.08) / 0.84))
            let flipEased = flipProgress * flipProgress * (3.0 - 2.0 * flipProgress)
            let rotX = (.pi / 2.0) - (.pi * flipEased)
            node.eulerAngles = SCNVector3(rotX, startYaw + (slot.yaw - startYaw) * eased, sinf(progress * .pi) * 0.14)
        }

        let hapticTick = SCNAction.run { [weak self] _ in
            guard let self, self.dealGeneration == generation else { return }
            DispatchQueue.main.async { self.lightHaptic.impactOccurred(intensity: 0.42) }
        }

        cardNode.runAction(SCNAction.sequence([
            SCNAction.wait(duration: startDelay),
            SCNAction.fadeIn(duration: 0.04),
            hapticTick,
            flyAndFlip
        ]))
    }

    func handleTap(at point: CGPoint, in view: SCNView) {
        let hits = view.hitTest(point, options: [.searchMode: SCNHitTestSearchMode.closest.rawValue])
        guard let hitNode = hits.first?.node,
              hitNode.parent === cardsContainer else { return }

        let isFaceUp = hitNode.eulerAngles.x < 0
        let startRotX = hitNode.eulerAngles.x
        let targetRotX: Float = isFaceUp ? (.pi / 2.0) : (-.pi / 2.0)
        let baseY = hitNode.position.y
        let duration = 0.32

        DispatchQueue.main.async { [weak self] in
            self?.lightHaptic.impactOccurred(intensity: 0.45)
        }

        let flip = SCNAction.customAction(duration: duration) { node, elapsed in
            let progress = Float(elapsed / CGFloat(duration))
            let eased = progress * progress * (3.0 - 2.0 * progress)
            let hopY = sinf(progress * .pi) * 1.15
            node.position.y = baseY + hopY
            node.eulerAngles.x = startRotX + (targetRotX - startRotX) * eased
        }
        hitNode.runAction(flip)
    }

    // MARK: - Layout
}

private extension CardSceneController {

    struct CardSlot {
        let posX: Float
        let posZ: Float
        let yaw: Float
        let scale: Float
    }

    func cardSlots(for count: Int) -> [CardSlot] {
        let wide = viewportAspect > 0.72
        let centerZ: Float = -0.35
        let jitter: () -> Float = { Float.random(in: -0.055...0.055) }

        switch count {
        case 1:
            return [CardSlot(posX: 0, posZ: centerZ, yaw: jitter() * 0.5, scale: wide ? 1.38 : 1.24)]
        case 2:
            let spreadX: Float = wide ? 1.35 : 1.12
            return [
                CardSlot(posX: -spreadX, posZ: centerZ, yaw: 0.06 + jitter(), scale: wide ? 1.15 : 0.98),
                CardSlot(posX: spreadX, posZ: centerZ, yaw: -0.06 + jitter(), scale: wide ? 1.15 : 0.98)
            ]
        case 3:
            return threeCardSlots(wide: wide, centerZ: centerZ, jitter: jitter)
        case 4:
            let spreadX: Float = wide ? 1.32 : 1.08
            let spreadZ: Float = wide ? 1.48 : 1.28
            let scale: Float = wide ? 0.98 : 0.86
            return [
                CardSlot(posX: -spreadX, posZ: centerZ - spreadZ, yaw: jitter(), scale: scale),
                CardSlot(posX: spreadX, posZ: centerZ - spreadZ, yaw: jitter(), scale: scale),
                CardSlot(posX: -spreadX, posZ: centerZ + spreadZ, yaw: jitter(), scale: scale),
                CardSlot(posX: spreadX, posZ: centerZ + spreadZ, yaw: jitter(), scale: scale)
            ]
        default:
            return multiRowCardSlots(count: count, wide: wide, centerZ: centerZ, jitter: jitter)
        }
    }

    func threeCardSlots(wide: Bool, centerZ: Float, jitter: () -> Float) -> [CardSlot] {
        if wide {
            return [
                CardSlot(posX: -2.1, posZ: centerZ + 0.1, yaw: 0.08 + jitter(), scale: 0.98),
                CardSlot(posX: 0, posZ: centerZ - 0.15, yaw: jitter(), scale: 0.98),
                CardSlot(posX: 2.1, posZ: centerZ + 0.1, yaw: -0.08 + jitter(), scale: 0.98)
            ]
        }
        return [
            CardSlot(posX: -1.10, posZ: centerZ - 1.25, yaw: 0.04 + jitter(), scale: 0.88),
            CardSlot(posX: 1.10, posZ: centerZ - 1.25, yaw: -0.04 + jitter(), scale: 0.88),
            CardSlot(posX: 0, posZ: centerZ + 1.25, yaw: jitter(), scale: 0.88)
        ]
    }

    func multiRowCardSlots(count: Int, wide: Bool, centerZ: Float, jitter: () -> Float) -> [CardSlot] {
        let colStep: Float = wide ? 1.85 : 1.42
        let rowStep: Float = wide ? 1.42 : 1.18
        let scale: Float = wide ? 0.88 : 0.68
        let topRow: [Float] = (count == 5) ? [-colStep * 0.55, colStep * 0.55] : [-colStep, 0, colStep]
        let bottomRow: [Float] = [-colStep, 0, colStep]
        return topRow.map { CardSlot(posX: $0, posZ: centerZ - rowStep, yaw: jitter(), scale: scale) }
            + bottomRow.map { CardSlot(posX: $0, posZ: centerZ + rowStep, yaw: jitter(), scale: scale) }
    }

    func relayoutCurrentCards() {
        let slots = cardSlots(for: currentCards.count)
        let nodes = cardsContainer.childNodes
        guard nodes.count == slots.count else { return }
        SCNTransaction.begin()
        SCNTransaction.animationDuration = 0.25
        for (idx, node) in nodes.enumerated() {
            let slot = slots[idx]
            node.position = SCNVector3(slot.posX, 0.032 + Float(idx) * 0.008, slot.posZ)
            node.scale = SCNVector3(slot.scale, slot.scale, slot.scale)
            node.eulerAngles.y = slot.yaw
        }
        SCNTransaction.commit()
    }

    func positionDeck() {
        let deckX: Float = viewportAspect > 0.72 ? -3.6 : -1.55
        deckNode.position = SCNVector3(deckX, 0.21, -3.75)
        deckNode.scale = SCNVector3(0.68, 0.68, 0.68)
        deckNode.eulerAngles = SCNVector3(.pi / 2, 0.14, 0)
    }

    // MARK: - Scene Setup

    func configureCamera() {
        let camera = SCNCamera()
        camera.usesOrthographicProjection = false
        camera.fieldOfView = 34.0
        camera.zNear = 0.5
        camera.zFar = 60.0
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 15.8, 7.6)
        cameraNode.look(at: SCNVector3(0, 0, -0.3))
        scene.rootNode.addChildNode(cameraNode)
    }

    func configureLighting() {
        scene.lightingEnvironment.contents = DiceGeometry.studioEnvironment
        scene.lightingEnvironment.intensity = 0.42

        let keyLight = SCNLight()
        keyLight.type = .directional
        keyLight.color = UIColor(red: 1.0, green: 0.985, blue: 0.96, alpha: 1.0)
        keyLight.intensity = 720
        keyLight.castsShadow = true
        keyLight.shadowMode = .forward
        keyLight.shadowRadius = 4.5
        keyLight.shadowSampleCount = 16
        keyLight.shadowMapSize = CGSize(width: 2048, height: 2048)
        keyLight.orthographicScale = 10.0
        keyLight.zNear = 1.0
        keyLight.zFar = 35.0
        keyLight.shadowColor = UIColor.black.withAlphaComponent(0.28)
        keyLightNode.light = keyLight
        keyLightNode.position = SCNVector3(-7.5, 13.0, 5.5)
        keyLightNode.look(at: SCNVector3(0, 0, -0.3))
        scene.rootNode.addChildNode(keyLightNode)

        let fillLight = SCNLight()
        fillLight.type = .directional
        fillLight.color = UIColor(red: 0.93, green: 0.96, blue: 1.0, alpha: 1.0)
        fillLight.intensity = 210
        fillLight.castsShadow = false
        fillLightNode.light = fillLight
        fillLightNode.position = SCNVector3(8.0, 9.0, 6.0)
        fillLightNode.look(at: SCNVector3(0, 0, -0.3))
        scene.rootNode.addChildNode(fillLightNode)

        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white
        ambientLight.intensity = 180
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
    }

    func configureDeck() {
        positionDeck()
        scene.rootNode.addChildNode(deckNode)
    }
}
