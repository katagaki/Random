import CoreGraphics
import SceneKit
import UIKit

enum CardGeometry {

    static let width: CGFloat = 1.95
    static let height: CGFloat = 2.68
    static let cornerRadius: CGFloat = 0.14
    static let thickness: CGFloat = 0.026

    private static var faceMaterialCache: [String: SCNMaterial] = [:]
    private static let cacheLock = NSLock()

    private static let cardBackMaterial: SCNMaterial = makeBackMaterial()
    private static let cardEdgeMaterial: SCNMaterial = {
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = UIColor(red: 0.94, green: 0.93, blue: 0.90, alpha: 1.0)
        material.roughness.contents = 0.65
        material.metalness.contents = 0.0
        return material
    }()

    private static let cardBasePath: UIBezierPath = {
        let rect = CGRect(x: -width * 0.5, y: -height * 0.5, width: width, height: height)
        let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius)
        path.flatness = 0.004
        return path
    }()

    static func makeCardNode(for card: PlayingCard) -> SCNNode {
        let shape = SCNShape(path: cardBasePath, extrusionDepth: thickness)
        shape.chamferRadius = 0.005
        shape.materials = [
            faceMaterial(for: card),
            cardBackMaterial,
            cardEdgeMaterial,
            cardEdgeMaterial,
            cardEdgeMaterial
        ]

        let node = SCNNode(geometry: shape)
        node.name = "card_\(card.imageName())"
        node.castsShadow = true
        return node
    }

    static func makeDeckNode() -> SCNNode {
        let deckHeight: CGFloat = 0.42
        let shape = SCNShape(path: cardBasePath, extrusionDepth: deckHeight)
        shape.chamferRadius = 0.01
        shape.materials = [
            cardBackMaterial,
            cardBackMaterial,
            makeDeckEdgeMaterial(),
            cardEdgeMaterial,
            cardEdgeMaterial
        ]

        let node = SCNNode(geometry: shape)
        node.name = "deck"
        node.castsShadow = true
        return node
    }

    private static func faceMaterial(for card: PlayingCard) -> SCNMaterial {
        let key = card.imageName()
        cacheLock.lock()
        if let cached = faceMaterialCache[key] {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        let texture = CardFaceRenderer.render(card: card)
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = texture
        material.diffuse.mipFilter = .linear
        material.diffuse.maxAnisotropy = 8
        material.roughness.contents = 0.68
        material.metalness.contents = 0.0
        material.clearCoat.contents = 0.0

        cacheLock.lock()
        faceMaterialCache[key] = material
        cacheLock.unlock()
        return material
    }

    private static func makeBackMaterial() -> SCNMaterial {
        let texSize = CGSize(width: 512, height: 704)
        let renderer = UIGraphicsImageRenderer(size: texSize)
        let image = renderer.image { ctx in
            drawOrnateCardBack(in: ctx.cgContext, size: texSize)
        }

        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = image
        material.diffuse.mipFilter = .linear
        material.diffuse.maxAnisotropy = 8
        material.roughness.contents = 0.52
        material.metalness.contents = 0.08
        material.clearCoat.contents = 0.0
        return material
    }
}

private extension CardGeometry {

    static func drawOrnateCardBack(in cgCtx: CGContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let gold = UIColor(red: 0.91, green: 0.80, blue: 0.54, alpha: 1.0)
        let softGold = UIColor(red: 0.91, green: 0.80, blue: 0.54, alpha: 0.26)

        // Ivory outer border
        UIColor(red: 0.985, green: 0.98, blue: 0.965, alpha: 1.0).setFill()
        cgCtx.fill(rect)

        // Deep royal midnight indigo field with subtle radial sapphire glow
        let fieldRect = rect.insetBy(dx: 26, dy: 26)
        let fieldPath = UIBezierPath(roundedRect: fieldRect, cornerRadius: 22)
        cgCtx.saveGState()
        fieldPath.addClip()

        let colors = [
            UIColor(red: 0.15, green: 0.25, blue: 0.48, alpha: 1.0).cgColor,
            UIColor(red: 0.08, green: 0.13, blue: 0.28, alpha: 1.0).cgColor
        ] as CFArray
        if let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors,
            locations: [0.0, 1.0]
        ) {
            cgCtx.drawRadialGradient(
                gradient,
                startCenter: center,
                startRadius: 20,
                endCenter: center,
                endRadius: size.height * 0.55,
                options: [.drawsAfterEndLocation]
            )
        }

        // Intricate woven guilloche diamond & dot lattice
        drawCardBackLattice(in: cgCtx, size: size, strokeColor: softGold)

        // Four-corner sunburst filigree fans
        drawCardBackCorners(in: cgCtx, fieldRect: fieldRect, gold: gold)
        cgCtx.restoreGState()

        // Double ornate gold frames with corner dots
        gold.withAlphaComponent(0.92).setStroke()
        let outerFrame = UIBezierPath(roundedRect: fieldRect.insetBy(dx: 10, dy: 10), cornerRadius: 14)
        outerFrame.lineWidth = 3.5
        outerFrame.stroke()

        gold.withAlphaComponent(0.60).setStroke()
        let innerFrame = UIBezierPath(roundedRect: fieldRect.insetBy(dx: 22, dy: 22), cornerRadius: 9)
        innerFrame.lineWidth = 1.6
        innerFrame.stroke()

        // Central celestial compass medallion & twin vertical crest ornaments
        drawCenterMedallion(in: cgCtx, center: center, gold: gold)
        drawTwinCrests(in: cgCtx, center: center, gold: gold)
    }

    static func drawCardBackLattice(in cgCtx: CGContext, size: CGSize, strokeColor: UIColor) {
        strokeColor.setStroke()
        let step: CGFloat = 32
        let path = UIBezierPath()
        path.lineWidth = 1.4
        for offset in stride(from: -size.height, through: size.width + size.height, by: step) {
            path.move(to: CGPoint(x: offset, y: 0))
            path.addLine(to: CGPoint(x: offset - size.height, y: size.height))
            path.move(to: CGPoint(x: offset, y: 0))
            path.addLine(to: CGPoint(x: offset + size.height, y: size.height))
        }
        path.stroke()

        // Tiny gold studs at lattice intersections
        strokeColor.withAlphaComponent(0.35).setFill()
        for posY in stride(from: step * 0.5, to: size.height, by: step) {
            for posX in stride(from: step * 0.5, to: size.width, by: step) {
                cgCtx.fillEllipse(in: CGRect(x: posX - 2.2, y: posY - 2.2, width: 4.4, height: 4.4))
            }
        }
    }

    static func drawCardBackCorners(in cgCtx: CGContext, fieldRect: CGRect, gold: UIColor) {
        let corners: [(CGPoint, CGFloat)] = [
            (CGPoint(x: fieldRect.minX + 22, y: fieldRect.minY + 22), 0),
            (CGPoint(x: fieldRect.maxX - 22, y: fieldRect.minY + 22), .pi * 0.5),
            (CGPoint(x: fieldRect.maxX - 22, y: fieldRect.maxY - 22), .pi),
            (CGPoint(x: fieldRect.minX + 22, y: fieldRect.maxY - 22), .pi * 1.5)
        ]

        for (origin, startAngle) in corners {
            cgCtx.saveGState()
            cgCtx.translateBy(x: origin.x, y: origin.y)
            cgCtx.rotate(by: startAngle)

            gold.withAlphaComponent(0.75).setStroke()
            for radius in [26.0, 44.0, 62.0] as [CGFloat] {
                let arc = UIBezierPath(
                    arcCenter: .zero,
                    radius: radius,
                    startAngle: 0,
                    endAngle: .pi * 0.5,
                    clockwise: true
                )
                arc.lineWidth = (radius == 44.0) ? 2.4 : 1.4
                arc.stroke()
            }

            // Sunburst rays inside corner fan
            for idx in 1...5 {
                let angle = (CGFloat(idx) / 6.0) * (.pi * 0.5)
                let ray = UIBezierPath()
                ray.move(to: CGPoint(x: cos(angle) * 26, y: sin(angle) * 26))
                ray.addLine(to: CGPoint(x: cos(angle) * 62, y: sin(angle) * 62))
                ray.lineWidth = 1.4
                ray.stroke()
            }
            cgCtx.restoreGState()
        }
    }

    static func drawCenterMedallion(in cgCtx: CGContext, center: CGPoint, gold: UIColor) {
        // Dark indigo backing disc so central rose pops crisply
        UIColor(red: 0.09, green: 0.16, blue: 0.34, alpha: 1.0).setFill()
        let disc = UIBezierPath(ovalIn: CGRect(x: center.x - 94, y: center.y - 94, width: 188, height: 188))
        disc.fill()

        gold.setStroke()
        disc.lineWidth = 3.2
        disc.stroke()

        // Scalloped 12-petal rosette ring
        let petalCount = 12
        for idx in 0..<petalCount {
            let angle = (CGFloat(idx) / CGFloat(petalCount)) * .pi * 2.0
            let petalCenter = CGPoint(x: center.x + cos(angle) * 62, y: center.y + sin(angle) * 62)
            let petal = UIBezierPath(
                ovalIn: CGRect(x: petalCenter.x - 16, y: petalCenter.y - 16, width: 32, height: 32)
            )
            gold.withAlphaComponent(0.55).setStroke()
            petal.lineWidth = 1.6
            petal.stroke()
        }

        // 8-point celestial compass star
        let star = UIBezierPath()
        let points = 16
        for idx in 0..<points {
            let angle = (CGFloat(idx) / CGFloat(points)) * .pi * 2.0 - .pi * 0.5
            let isMajor = (idx % 4 == 0)
            let isTip = (idx % 2 == 0)
            let radius: CGFloat = isMajor ? 82 : (isTip ? 58 : 22)
            let point = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
            if idx == 0 {
                star.move(to: point)
            } else {
                star.addLine(to: point)
            }
        }
        star.close()
        gold.withAlphaComponent(0.92).setFill()
        star.fill()

        // Inner sapphire jewel
        UIColor(red: 0.12, green: 0.22, blue: 0.44, alpha: 1.0).setFill()
        let jewel = UIBezierPath(ovalIn: CGRect(x: center.x - 16, y: center.y - 16, width: 32, height: 32))
        jewel.fill()
        gold.setStroke()
        jewel.lineWidth = 2.5
        jewel.stroke()

        gold.setFill()
        cgCtx.fillEllipse(in: CGRect(x: center.x - 5.5, y: center.y - 5.5, width: 11, height: 11))
    }

    static func drawTwinCrests(in cgCtx: CGContext, center: CGPoint, gold: UIColor) {
        for sign in [-1.0, 1.0] as [CGFloat] {
            let crestY = center.y + sign * 184
            let crest = UIBezierPath()
            crest.move(to: CGPoint(x: center.x, y: crestY - 38))
            crest.addLine(to: CGPoint(x: center.x + 28, y: crestY))
            crest.addLine(to: CGPoint(x: center.x, y: crestY + 38))
            crest.addLine(to: CGPoint(x: center.x - 28, y: crestY))
            crest.close()

            UIColor(red: 0.09, green: 0.16, blue: 0.34, alpha: 1.0).setFill()
            crest.fill()
            gold.withAlphaComponent(0.9).setStroke()
            crest.lineWidth = 2.5
            crest.stroke()

            // Flanking gold diamond pips
            gold.withAlphaComponent(0.85).setFill()
            for side in [-1.0, 1.0] as [CGFloat] {
                let sideX = center.x + side * 58
                let pip = UIBezierPath()
                pip.move(to: CGPoint(x: sideX, y: crestY - 12))
                pip.addLine(to: CGPoint(x: sideX + 10, y: crestY))
                pip.addLine(to: CGPoint(x: sideX, y: crestY + 12))
                pip.addLine(to: CGPoint(x: sideX - 10, y: crestY))
                pip.close()
                pip.fill()
            }

            // Inner small gold diamond
            let inner = UIBezierPath()
            inner.move(to: CGPoint(x: center.x, y: crestY - 15))
            inner.addLine(to: CGPoint(x: center.x + 11, y: crestY))
            inner.addLine(to: CGPoint(x: center.x, y: crestY + 15))
            inner.addLine(to: CGPoint(x: center.x - 11, y: crestY))
            inner.close()
            inner.fill()
        }
    }

    static func makeDeckEdgeMaterial() -> SCNMaterial {
        let texSize = CGSize(width: 64, height: 128)
        let renderer = UIGraphicsImageRenderer(size: texSize)
        let image = renderer.image { ctx in
            let cgCtx = ctx.cgContext
            UIColor(red: 0.94, green: 0.93, blue: 0.90, alpha: 1.0).setFill()
            cgCtx.fill(CGRect(origin: .zero, size: texSize))
            UIColor.black.withAlphaComponent(0.14).setFill()
            for lineY in stride(from: 0, to: Int(texSize.height), by: 4) {
                cgCtx.fill(CGRect(x: 0, y: CGFloat(lineY), width: texSize.width, height: 1))
            }
        }
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = image
        material.roughness.contents = 0.65
        material.metalness.contents = 0.0
        return material
    }
}
