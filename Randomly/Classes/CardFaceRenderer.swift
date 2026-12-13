import CoreGraphics
import UIKit

enum CardFaceRenderer {

    private static let cardWhite = UIColor(red: 0.992, green: 0.988, blue: 0.978, alpha: 1.0)
    private static let redSuit = UIColor(red: 0.78, green: 0.13, blue: 0.16, alpha: 1.0)
    private static let blackSuit = UIColor(red: 0.10, green: 0.11, blue: 0.15, alpha: 1.0)
    private static let goldAccent = UIColor(red: 0.84, green: 0.70, blue: 0.36, alpha: 1.0)
    private static let royalNavy = UIColor(red: 0.13, green: 0.21, blue: 0.40, alpha: 1.0)

    static func render(card: PlayingCard) -> UIImage {
        let size = CGSize(width: 512, height: 704)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let cgCtx = ctx.cgContext
            let rect = CGRect(origin: .zero, size: size)
            let suitColor = (card.type == .heart || card.type == .diamond) ? redSuit : blackSuit

            cardWhite.setFill()
            cgCtx.fill(rect)

            // Subtle tactile cardstock border
            UIColor.black.withAlphaComponent(0.06).setStroke()
            let outerBorder = UIBezierPath(roundedRect: rect.insetBy(dx: 3, dy: 3), cornerRadius: 34)
            outerBorder.lineWidth = 3
            outerBorder.stroke()

            drawCornerIndices(in: cgCtx, size: size, card: card, color: suitColor)

            switch card.number {
            case 1:
                drawAceCenter(in: cgCtx, size: size, type: card.type, color: suitColor)
            case 2...10:
                drawNumberPips(in: cgCtx, size: size, card: card, color: suitColor)
            default:
                CourtCardArt.drawCourtCard(
                    in: cgCtx,
                    size: size,
                    card: card,
                    suitColor: suitColor,
                    drawSuit: { type, ctx, center, radius, inverted in
                        drawSuit(type, in: ctx, center: center, radius: radius, inverted: inverted)
                    }
                )
            }
        }
    }

    // MARK: - Corner Rank & Mini Suit

    private static func drawCornerIndices(in cgCtx: CGContext, size: CGSize, card: PlayingCard, color: UIColor) {
        drawSingleCorner(in: cgCtx, card: card, color: color)

        cgCtx.saveGState()
        cgCtx.translateBy(x: size.width, y: size.height)
        cgCtx.rotate(by: .pi)
        drawSingleCorner(in: cgCtx, card: card, color: color)
        cgCtx.restoreGState()
    }

    private static func drawSingleCorner(in cgCtx: CGContext, card: PlayingCard, color: UIColor) {
        let label = rankLabel(for: card.number)
        let fontSize: CGFloat = (card.number == 10) ? 58 : 64
        let baseFont = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        let font: UIFont
        if let serif = baseFont.fontDescriptor.withDesign(.serif) {
            font = UIFont(descriptor: serif, size: fontSize)
        } else {
            font = baseFont
        }

        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .kern: (card.number == 10) ? -4.5 : -1.0
        ]
        let text = NSAttributedString(string: label, attributes: attrs)
        let textSize = text.size()
        let cornerCenterX: CGFloat = 54
        let rankTopY: CGFloat = 24

        text.draw(at: CGPoint(x: cornerCenterX - textSize.width * 0.5, y: rankTopY))
        color.setFill()
        drawSuit(
            card.type,
            in: cgCtx,
            center: CGPoint(x: cornerCenterX, y: rankTopY + textSize.height + 20),
            radius: 20,
            inverted: false
        )
    }

    private static func rankLabel(for number: Int) -> String {
        switch number {
        case 1: return "A"
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        default: return "\(number)"
        }
    }

    // MARK: - Ace & Number Pip Layouts

    private static func drawAceCenter(in cgCtx: CGContext, size: CGSize, type: PlayingCardType, color: UIColor) {
        let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
        let radius: CGFloat = (type == .spade) ? 112 : 94
        color.setFill()
        drawSuit(type, in: cgCtx, center: center, radius: radius, inverted: false)

        if type == .spade {
            // Subtle inner gold filigree ring on the Ace of Spades
            goldAccent.withAlphaComponent(0.9).setStroke()
            let ring = UIBezierPath(ovalIn: CGRect(x: center.x - 36, y: center.y - 30, width: 72, height: 72))
            ring.lineWidth = 4.5
            ring.stroke()

            let innerPip = UIBezierPath(ovalIn: CGRect(x: center.x - 10, y: center.y - 4, width: 20, height: 20))
            goldAccent.withAlphaComponent(0.9).setFill()
            innerPip.fill()
        }
    }

    private struct PipPlacement {
        let normX: CGFloat
        let normY: CGFloat
        let inverted: Bool
    }

    private static func drawNumberPips(in cgCtx: CGContext, size: CGSize, card: PlayingCard, color: UIColor) {
        let area = CGRect(x: 112, y: 92, width: size.width - 224, height: size.height - 184)
        let pipRadius: CGFloat = (card.number >= 9) ? 40 : 44

        color.setFill()
        for pip in pipLayout(for: card.number) {
            let pos = CGPoint(
                x: area.minX + pip.normX * area.width,
                y: area.minY + pip.normY * area.height
            )
            drawSuit(card.type, in: cgCtx, center: pos, radius: pipRadius, inverted: pip.inverted)
        }
    }

    private static func pipLayout(for number: Int) -> [PipPlacement] {
        let left: CGFloat = 0.22
        let mid: CGFloat = 0.50
        let right: CGFloat = 0.78
        let pair: (CGFloat, Bool) -> [PipPlacement] = { normY, inv in
            [PipPlacement(normX: left, normY: normY, inverted: inv),
             PipPlacement(normX: right, normY: normY, inverted: inv)]
        }

        switch number {
        case 2:
            return [PipPlacement(normX: mid, normY: 0.14, inverted: false),
                    PipPlacement(normX: mid, normY: 0.86, inverted: true)]
        case 3:
            return pipLayout(for: 2) + [PipPlacement(normX: mid, normY: 0.50, inverted: false)]
        case 4:
            return pair(0.15, false) + pair(0.85, true)
        case 5:
            return pipLayout(for: 4) + [PipPlacement(normX: mid, normY: 0.50, inverted: false)]
        case 6:
            return pipLayout(for: 4) + pair(0.50, false)
        case 7:
            return pipLayout(for: 6) + [PipPlacement(normX: mid, normY: 0.32, inverted: false)]
        case 8:
            return pipLayout(for: 7) + [PipPlacement(normX: mid, normY: 0.68, inverted: true)]
        case 9:
            return pair(0.12, false) + pair(0.37, false)
                + [PipPlacement(normX: mid, normY: 0.50, inverted: false)]
                + pair(0.63, true) + pair(0.88, true)
        default:
            return pair(0.12, false) + [PipPlacement(normX: mid, normY: 0.25, inverted: false)]
                + pair(0.37, false) + pair(0.63, true)
                + [PipPlacement(normX: mid, normY: 0.75, inverted: true)] + pair(0.88, true)
        }
    }

}

// MARK: - Vector Suit Paths

private extension CardFaceRenderer {

    static func drawSuit(
        _ type: PlayingCardType,
        in cgCtx: CGContext,
        center: CGPoint,
        radius: CGFloat,
        inverted: Bool
    ) {
        cgCtx.saveGState()
        cgCtx.translateBy(x: center.x, y: center.y)
        if inverted {
            cgCtx.rotate(by: .pi)
        }

        switch type {
        case .heart:
            drawHeartPath(radius: radius).fill()
        case .diamond:
            drawDiamondPath(radius: radius).fill()
        case .spade:
            drawSpadePath(radius: radius).fill()
        case .club:
            drawClubPath(radius: radius).fill()
        }
        cgCtx.restoreGState()
    }

    static func drawHeartPath(radius: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: radius * 0.96))
        path.addCurve(
            to: CGPoint(x: -radius * 0.96, y: -radius * 0.22),
            controlPoint1: CGPoint(x: -radius * 0.42, y: radius * 0.54),
            controlPoint2: CGPoint(x: -radius * 0.96, y: radius * 0.22)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: -radius * 0.42),
            controlPoint1: CGPoint(x: -radius * 0.96, y: -radius * 0.95),
            controlPoint2: CGPoint(x: -radius * 0.16, y: -radius * 0.98)
        )
        path.addCurve(
            to: CGPoint(x: radius * 0.96, y: -radius * 0.22),
            controlPoint1: CGPoint(x: radius * 0.16, y: -radius * 0.98),
            controlPoint2: CGPoint(x: radius * 0.96, y: -radius * 0.95)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: radius * 0.96),
            controlPoint1: CGPoint(x: radius * 0.96, y: radius * 0.22),
            controlPoint2: CGPoint(x: radius * 0.42, y: radius * 0.54)
        )
        path.close()
        return path
    }

    static func drawDiamondPath(radius: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: -radius))
        path.addQuadCurve(
            to: CGPoint(x: radius * 0.80, y: 0),
            controlPoint: CGPoint(x: radius * 0.34, y: -radius * 0.36)
        )
        path.addQuadCurve(
            to: CGPoint(x: 0, y: radius),
            controlPoint: CGPoint(x: radius * 0.34, y: radius * 0.36)
        )
        path.addQuadCurve(
            to: CGPoint(x: -radius * 0.80, y: 0),
            controlPoint: CGPoint(x: -radius * 0.34, y: radius * 0.36)
        )
        path.addQuadCurve(
            to: CGPoint(x: 0, y: -radius),
            controlPoint: CGPoint(x: -radius * 0.34, y: -radius * 0.36)
        )
        path.close()
        return path
    }

    static func drawSpadePath(radius: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 0, y: -radius))
        path.addCurve(
            to: CGPoint(x: -radius * 0.92, y: radius * 0.16),
            controlPoint1: CGPoint(x: -radius * 0.38, y: -radius * 0.54),
            controlPoint2: CGPoint(x: -radius * 0.92, y: -radius * 0.24)
        )
        path.addCurve(
            to: CGPoint(x: -radius * 0.12, y: radius * 0.38),
            controlPoint1: CGPoint(x: -radius * 0.92, y: radius * 0.72),
            controlPoint2: CGPoint(x: -radius * 0.30, y: radius * 0.70)
        )
        path.addQuadCurve(
            to: CGPoint(x: -radius * 0.36, y: radius * 0.94),
            controlPoint: CGPoint(x: -radius * 0.12, y: radius * 0.74)
        )
        path.addLine(to: CGPoint(x: radius * 0.36, y: radius * 0.94))
        path.addQuadCurve(
            to: CGPoint(x: radius * 0.12, y: radius * 0.38),
            controlPoint: CGPoint(x: radius * 0.12, y: radius * 0.74)
        )
        path.addCurve(
            to: CGPoint(x: radius * 0.92, y: radius * 0.16),
            controlPoint1: CGPoint(x: radius * 0.30, y: radius * 0.70),
            controlPoint2: CGPoint(x: radius * 0.92, y: radius * 0.72)
        )
        path.addCurve(
            to: CGPoint(x: 0, y: -radius),
            controlPoint1: CGPoint(x: radius * 0.92, y: -radius * 0.24),
            controlPoint2: CGPoint(x: radius * 0.38, y: -radius * 0.54)
        )
        path.close()
        return path
    }

    static func drawClubPath(radius: CGFloat) -> UIBezierPath {
        let path = UIBezierPath()
        let lobeR = radius * 0.44
        let lobes = [
            CGPoint(x: 0, y: -radius * 0.42),
            CGPoint(x: -radius * 0.44, y: radius * 0.10),
            CGPoint(x: radius * 0.44, y: radius * 0.10)
        ]
        for center in lobes {
            path.append(UIBezierPath(
                ovalIn: CGRect(x: center.x - lobeR, y: center.y - lobeR, width: lobeR * 2, height: lobeR * 2)
            ))
        }
        // Clockwise center join matching UIBezierPath(ovalIn:) winding
        let coreR = radius * 0.24
        path.append(UIBezierPath(
            ovalIn: CGRect(x: -coreR, y: -coreR - radius * 0.04, width: coreR * 2, height: coreR * 2)
        ))
        // Clockwise tapered stem so non-zero winding rule stays solid where it meets the lobes
        let stem = UIBezierPath()
        stem.move(to: CGPoint(x: -radius * 0.14, y: -radius * 0.14))
        stem.addLine(to: CGPoint(x: radius * 0.14, y: -radius * 0.14))
        stem.addQuadCurve(
            to: CGPoint(x: radius * 0.36, y: radius * 0.94),
            controlPoint: CGPoint(x: radius * 0.12, y: radius * 0.68)
        )
        stem.addLine(to: CGPoint(x: -radius * 0.36, y: radius * 0.94))
        stem.addQuadCurve(
            to: CGPoint(x: -radius * 0.14, y: -radius * 0.14),
            controlPoint: CGPoint(x: -radius * 0.12, y: radius * 0.68)
        )
        stem.close()
        path.append(stem)
        return path
    }
}
