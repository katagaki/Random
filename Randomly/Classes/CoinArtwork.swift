import CoreGraphics
import UIKit

enum CoinArtwork {

    static func drawFaceHeight(in context: CGContext, size: Int, isHeads: Bool) {
        let dim = CGFloat(size)
        let center = CGPoint(x: dim * 0.5, y: dim * 0.5)
        context.setAllowsAntialiasing(true)
        context.setShouldAntialias(true)

        context.setFillColor(gray: 0.12, alpha: 1.0)
        context.fill(CGRect(x: 0, y: 0, width: dim, height: dim))

        drawRimAndBeads(in: context, center: center, dim: dim)
        if isHeads {
            drawPortraitHeads(in: context, center: center, dim: dim)
        } else {
            drawHundredReverse(in: context, center: center, dim: dim)
        }
    }

    private static func drawRimAndBeads(in context: CGContext, center: CGPoint, dim: CGFloat) {
        context.setStrokeColor(gray: 0.92, alpha: 1.0)
        context.setLineWidth(dim * 0.045)
        context.addArc(center: center, radius: dim * 0.468, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.strokePath()

        context.setStrokeColor(gray: 0.65, alpha: 1.0)
        context.setLineWidth(dim * 0.008)
        context.addArc(center: center, radius: dim * 0.425, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.strokePath()

        let beadCount = 60
        let ringRadius = dim * 0.404
        let beadRadius = dim * 0.0085
        context.setFillColor(gray: 0.80, alpha: 1.0)
        for index in 0..<beadCount {
            let angle = (CGFloat(index) / CGFloat(beadCount)) * .pi * 2.0
            let posX = center.x + cos(angle) * ringRadius
            let posY = center.y + sin(angle) * ringRadius
            context.fillEllipse(in: CGRect(
                x: posX - beadRadius, y: posY - beadRadius, width: beadRadius * 2, height: beadRadius * 2
            ))
        }
    }

    private static func drawPortraitHeads(in context: CGContext, center: CGPoint, dim: CGFloat) {
        context.saveGState()
        context.translateBy(x: center.x, y: center.y)
        context.rotate(by: -.pi * 0.5)
        context.scaleBy(x: 1, y: -1)
        context.translateBy(x: 0, y: dim * 0.055)

        drawDiamond(in: context, center: CGPoint(x: -dim * 0.29, y: -dim * 0.03), radius: dim * 0.024)
        drawDiamond(in: context, center: CGPoint(x: dim * 0.29, y: -dim * 0.03), radius: dim * 0.024)

        context.setFillColor(gray: 0.76, alpha: 1.0)
        context.addPath(makeBustSilhouette(dim: dim))
        context.fillPath()

        drawBobHair(in: context, dim: dim)
        drawPortraitDetails(in: context, dim: dim)
        drawBandanaEars(in: context, dim: dim)
        context.restoreGState()
    }

    private static func makeBustSilhouette(dim: CGFloat) -> CGPath {
        let bust = CGMutablePath()
        bust.move(to: CGPoint(x: -dim * 0.16, y: dim * 0.23))
        bust.addQuadCurve(to: CGPoint(x: dim * 0.15, y: dim * 0.21), control: CGPoint(x: 0, y: dim * 0.28))
        bust.addCurve(
            to: CGPoint(x: dim * 0.075, y: dim * 0.095),
            control1: CGPoint(x: dim * 0.105, y: dim * 0.175),
            control2: CGPoint(x: dim * 0.075, y: dim * 0.14)
        )
        bust.addCurve(
            to: CGPoint(x: dim * 0.145, y: dim * 0.04),
            control1: CGPoint(x: dim * 0.115, y: dim * 0.09),
            control2: CGPoint(x: dim * 0.15, y: dim * 0.07)
        )
        bust.addQuadCurve(to: CGPoint(x: dim * 0.14, y: dim * 0.008), control: CGPoint(x: dim * 0.128, y: dim * 0.025))
        bust.addCurve(
            to: CGPoint(x: dim * 0.178, y: -dim * 0.032),
            control1: CGPoint(x: dim * 0.15, y: -dim * 0.005),
            control2: CGPoint(x: dim * 0.188, y: -dim * 0.018)
        )
        bust.addCurve(
            to: CGPoint(x: dim * 0.14, y: -dim * 0.118),
            control1: CGPoint(x: dim * 0.158, y: -dim * 0.064),
            control2: CGPoint(x: dim * 0.154, y: -dim * 0.095)
        )
        bust.addCurve(
            to: CGPoint(x: dim * 0.02, y: -dim * 0.238),
            control1: CGPoint(x: dim * 0.13, y: -dim * 0.182),
            control2: CGPoint(x: dim * 0.09, y: -dim * 0.23)
        )
        bust.addCurve(
            to: CGPoint(x: -dim * 0.175, y: -dim * 0.075),
            control1: CGPoint(x: -dim * 0.105, y: -dim * 0.248),
            control2: CGPoint(x: -dim * 0.185, y: -dim * 0.175)
        )
        bust.addCurve(
            to: CGPoint(x: -dim * 0.11, y: dim * 0.085),
            control1: CGPoint(x: -dim * 0.175, y: dim * 0.005),
            control2: CGPoint(x: -dim * 0.13, y: dim * 0.042)
        )
        bust.addCurve(
            to: CGPoint(x: -dim * 0.16, y: dim * 0.23),
            control1: CGPoint(x: -dim * 0.10, y: dim * 0.135),
            control2: CGPoint(x: -dim * 0.135, y: dim * 0.19)
        )
        bust.closeSubpath()
        return bust
    }

    private static func drawBobHair(in context: CGContext, dim: CGFloat) {
        let bob = CGMutablePath()
        bob.move(to: CGPoint(x: dim * 0.095, y: -dim * 0.195))
        bob.addQuadCurve(
            to: CGPoint(x: dim * 0.175, y: -dim * 0.085),
            control: CGPoint(x: dim * 0.165, y: -dim * 0.165)
        )
        bob.addQuadCurve(
            to: CGPoint(x: dim * 0.095, y: -dim * 0.115),
            control: CGPoint(x: dim * 0.13, y: -dim * 0.088)
        )
        bob.addCurve(
            to: CGPoint(x: dim * 0.055, y: dim * 0.095),
            control1: CGPoint(x: dim * 0.09, y: -dim * 0.03),
            control2: CGPoint(x: dim * 0.085, y: dim * 0.045)
        )
        bob.addQuadCurve(to: CGPoint(x: -dim * 0.005, y: dim * 0.025), control: CGPoint(x: dim * 0.015, y: dim * 0.075))
        bob.addCurve(
            to: CGPoint(x: -dim * 0.195, y: dim * 0.115),
            control1: CGPoint(x: -dim * 0.055, y: dim * 0.125),
            control2: CGPoint(x: -dim * 0.145, y: dim * 0.145)
        )
        bob.addQuadCurve(to: CGPoint(x: -dim * 0.235, y: dim * 0.055), control: CGPoint(x: -dim * 0.23, y: dim * 0.105))
        bob.addCurve(
            to: CGPoint(x: -dim * 0.145, y: -dim * 0.205),
            control1: CGPoint(x: -dim * 0.245, y: -dim * 0.055),
            control2: CGPoint(x: -dim * 0.225, y: -dim * 0.155)
        )
        bob.addQuadCurve(
            to: CGPoint(x: dim * 0.095, y: -dim * 0.195),
            control: CGPoint(x: -dim * 0.025, y: -dim * 0.275)
        )
        bob.closeSubpath()

        context.setFillColor(gray: 0.85, alpha: 1.0)
        context.addPath(bob)
        context.fillPath()

        context.setStrokeColor(gray: 0.64, alpha: 1.0)
        context.setLineWidth(dim * 0.010)
        context.setLineCap(.round)
        context.move(to: CGPoint(x: -dim * 0.04, y: -dim * 0.20))
        context.addQuadCurve(
            to: CGPoint(x: -dim * 0.155, y: dim * 0.085),
            control: CGPoint(x: -dim * 0.165, y: -dim * 0.06)
        )
        context.move(to: CGPoint(x: dim * 0.02, y: -dim * 0.175))
        context.addQuadCurve(
            to: CGPoint(x: -dim * 0.065, y: dim * 0.065),
            control: CGPoint(x: -dim * 0.065, y: -dim * 0.05)
        )
        context.strokePath()
    }

    private static func drawBandanaEars(in context: CGContext, dim: CGFloat) {
        let knot = CGPoint(x: dim * 0.045, y: -dim * 0.232)

        context.setStrokeColor(gray: 0.94, alpha: 1.0)
        context.setLineWidth(dim * 0.022)
        context.setLineCap(.round)
        context.move(to: CGPoint(x: knot.x + dim * 0.02, y: knot.y + dim * 0.015))
        context.addQuadCurve(
            to: CGPoint(x: -dim * 0.125, y: -dim * 0.095),
            control: CGPoint(x: -dim * 0.06, y: -dim * 0.19)
        )
        context.strokePath()

        let backEar = CGMutablePath()
        backEar.move(to: knot)
        backEar.addQuadCurve(
            to: CGPoint(x: -dim * 0.065, y: -dim * 0.375),
            control: CGPoint(x: -dim * 0.055, y: -dim * 0.275)
        )
        backEar.addQuadCurve(to: knot, control: CGPoint(x: dim * 0.035, y: -dim * 0.325))
        backEar.closeSubpath()
        context.setFillColor(gray: 0.92, alpha: 1.0)
        context.addPath(backEar)
        context.fillPath()

        let frontEar = CGMutablePath()
        frontEar.move(to: knot)
        frontEar.addQuadCurve(
            to: CGPoint(x: dim * 0.215, y: -dim * 0.295),
            control: CGPoint(x: dim * 0.115, y: -dim * 0.315)
        )
        frontEar.addQuadCurve(to: knot, control: CGPoint(x: dim * 0.145, y: -dim * 0.23))
        frontEar.closeSubpath()
        context.setFillColor(gray: 0.94, alpha: 1.0)
        context.addPath(frontEar)
        context.fillPath()

        context.setStrokeColor(gray: 0.45, alpha: 1.0)
        context.setLineWidth(dim * 0.007)
        context.addArc(
            center: CGPoint(x: dim * 0.155, y: -dim * 0.278),
            radius: dim * 0.013,
            startAngle: 0,
            endAngle: .pi * 2,
            clockwise: false
        )
        context.strokePath()

        context.setFillColor(gray: 0.98, alpha: 1.0)
        context.fillEllipse(in: CGRect(
            x: knot.x - dim * 0.028,
            y: knot.y - dim * 0.022,
            width: dim * 0.056,
            height: dim * 0.044
        ))
    }

    private static func drawPortraitDetails(in context: CGContext, dim: CGFloat) {
        context.setStrokeColor(gray: 0.44, alpha: 1.0)
        context.setLineWidth(dim * 0.012)
        context.setLineCap(.round)
        context.move(to: CGPoint(x: dim * 0.092, y: -dim * 0.072))
        context.addQuadCurve(
            to: CGPoint(x: dim * 0.136, y: -dim * 0.070),
            control: CGPoint(x: dim * 0.114, y: -dim * 0.085)
        )
        context.strokePath()

        context.setStrokeColor(gray: 0.90, alpha: 1.0)
        context.setLineWidth(dim * 0.016)
        context.move(to: CGPoint(x: -dim * 0.12, y: dim * 0.195))
        context.addQuadCurve(
            to: CGPoint(x: dim * 0.10, y: dim * 0.185),
            control: CGPoint(x: -dim * 0.01, y: dim * 0.225)
        )
        context.strokePath()
    }
}

private extension CoinArtwork {

    static func drawHundredReverse(in context: CGContext, center: CGPoint, dim: CGFloat) {
        let fontSize = dim * 0.38
        let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        let serifFont = font.fontDescriptor.withDesign(.serif).map { UIFont(descriptor: $0, size: fontSize) } ?? font
        let attrs: [NSAttributedString.Key: Any] = [
            .font: serifFont,
            .foregroundColor: UIColor(white: 0.96, alpha: 1.0),
            .kern: -dim * 0.020
        ]
        let text = NSAttributedString(string: "100", attributes: attrs)
        let textSize = text.size()
        let visualMidY = serifFont.ascender - serifFont.capHeight * 0.5

        context.saveGState()
        context.translateBy(x: 0, y: dim)
        context.scaleBy(x: 1, y: -1)
        context.translateBy(x: center.x, y: center.y)
        context.scaleBy(x: -1.0, y: 1.32)
        UIGraphicsPushContext(context)
        text.draw(at: CGPoint(x: -textSize.width * 0.5, y: -visualMidY))
        UIGraphicsPopContext()
        context.restoreGState()
    }

    static func drawDiamond(in context: CGContext, center: CGPoint, radius: CGFloat) {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: center.x, y: center.y - radius))
        path.addLine(to: CGPoint(x: center.x + radius, y: center.y))
        path.addLine(to: CGPoint(x: center.x, y: center.y + radius))
        path.addLine(to: CGPoint(x: center.x - radius, y: center.y))
        path.closeSubpath()
        context.setFillColor(gray: 0.88, alpha: 1.0)
        context.addPath(path)
        context.fillPath()
    }
}
