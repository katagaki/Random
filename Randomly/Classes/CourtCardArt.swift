import CoreGraphics
import UIKit

enum CourtCardArt {

    private static let ink = UIColor(red: 0.09, green: 0.10, blue: 0.13, alpha: 1.0)
    private static let cardWhite = UIColor(red: 0.992, green: 0.988, blue: 0.978, alpha: 1.0)

    static func drawCourtCard(
        in cgCtx: CGContext,
        size: CGSize,
        card: PlayingCard,
        suitColor: UIColor,
        drawSuit: (PlayingCardType, CGContext, CGPoint, CGFloat, Bool) -> Void
    ) {
        let frameRect = CGRect(x: 92, y: 62, width: size.width - 184, height: size.height - 124)

        cardWhite.setFill()
        cgCtx.fill(frameRect)

        cgCtx.saveGState()
        cgCtx.clip(to: frameRect)

        if let artwork = UIImage(named: assetName(for: card.number)) {
            artwork.draw(in: frameRect)
        }

        // Classic upper-left and inverted lower-right suit emblems inside the court box
        suitColor.setFill()
        drawSuit(
            card.type,
            cgCtx,
            CGPoint(x: frameRect.minX + 40, y: frameRect.minY + 46),
            26,
            false
        )
        drawSuit(
            card.type,
            cgCtx,
            CGPoint(x: frameRect.maxX - 40, y: frameRect.maxY - 46),
            26,
            true
        )

        cgCtx.restoreGState()

        // Crisp classic black hairline court frame
        ink.setStroke()
        cgCtx.setLineWidth(2.6)
        cgCtx.stroke(frameRect)
    }

    private static func assetName(for rank: Int) -> String {
        switch rank {
        case 11: return "CourtJack"
        case 12: return "CourtQueen"
        default: return "CourtKing"
        }
    }
}
