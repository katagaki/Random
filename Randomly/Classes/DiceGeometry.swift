import CoreGraphics
import SceneKit
import UIKit

enum DicePhysicsCategory {
    static let die = 1 << 0
    static let floor = 1 << 1
    static let wall = 1 << 2
}

enum DiceGeometry {

    static let sideLength: CGFloat = 1.25
    static let chamferRadius: CGFloat = sideLength * 0.16

    // SCNBox material order: [+Z, +X, -Z, -X, +Y, -Y]
    // Opposite faces sum to 7; looking at (+Y, +Z, +X) gives 1 -> 2 -> 3 counterclockwise.
    private static let faceValues = [2, 3, 5, 4, 1, 6]

    static func topFaceValue(for presentationNode: SCNNode) -> Int {
        let localUp = presentationNode.convertVector(SCNVector3(0, 1, 0), from: nil)
        let candidates: [(Int, Float)] = [
            (3, localUp.x), (4, -localUp.x),
            (1, localUp.y), (6, -localUp.y),
            (2, localUp.z), (5, -localUp.z)
        ]
        return candidates.max(by: { $0.1 < $1.1 })?.0 ?? 1
    }

    private static let cachedMaterials: [SCNMaterial] = faceValues.map { makeFaceMaterial(value: $0) }

    private static let cachedPhysicsShape: SCNPhysicsShape = {
        let box = SCNBox(
            width: sideLength,
            height: sideLength,
            length: sideLength,
            chamferRadius: chamferRadius
        )
        box.chamferSegmentCount = 4
        return SCNPhysicsShape(
            geometry: box,
            options: [.type: SCNPhysicsShape.ShapeType.convexHull]
        )
    }()

    static let studioEnvironment: CGImage = makeStudioEnvironmentMap()

    static func makeDieNode() -> SCNNode {
        let box = SCNBox(
            width: sideLength,
            height: sideLength,
            length: sideLength,
            chamferRadius: chamferRadius
        )
        box.chamferSegmentCount = 8
        box.materials = cachedMaterials

        let node = SCNNode(geometry: box)
        node.name = "die"
        node.castsShadow = true

        let body = SCNPhysicsBody(type: .dynamic, shape: cachedPhysicsShape)
        body.mass = 1.0
        body.restitution = 0.28
        body.friction = 0.58
        body.rollingFriction = 0.08
        body.damping = 0.10
        body.angularDamping = 0.18
        body.continuousCollisionDetectionThreshold = 0.4
        body.categoryBitMask = DicePhysicsCategory.die
        body.collisionBitMask = DicePhysicsCategory.die | DicePhysicsCategory.floor | DicePhysicsCategory.wall
        body.contactTestBitMask = DicePhysicsCategory.die | DicePhysicsCategory.floor | DicePhysicsCategory.wall
        node.physicsBody = body

        return node
    }

    fileprivate struct PipPoint {
        let coordX: Float
        let coordY: Float
    }

    fileprivate struct FaceStyle {
        let pips: [PipPoint]
        let pipRadius: Float
        let rimWidth: Float
        let depthScale: Float
        let pipRed: Float
        let pipGreen: Float
        let pipBlue: Float
    }

    fileprivate struct PixelSample {
        let red: Float
        let green: Float
        let blue: Float
        let normalX: Float
        let normalY: Float
        let normalZ: Float
        let roughness: Float
    }

    fileprivate struct FaceMaps {
        let diffuse: CGImage
        let normal: CGImage
        let roughness: CGImage
    }
}

private extension DiceGeometry {

    static func pipCenters(for value: Int) -> [PipPoint] {
        let offset: Float = 0.24
        let center: Float = 0.5
        switch value {
        case 1:
            return [PipPoint(coordX: center, coordY: center)]
        case 2:
            return [
                PipPoint(coordX: center - offset, coordY: center - offset),
                PipPoint(coordX: center + offset, coordY: center + offset)
            ]
        case 3:
            return [
                PipPoint(coordX: center - offset, coordY: center - offset),
                PipPoint(coordX: center, coordY: center),
                PipPoint(coordX: center + offset, coordY: center + offset)
            ]
        case 4:
            return [
                PipPoint(coordX: center - offset, coordY: center - offset),
                PipPoint(coordX: center + offset, coordY: center - offset),
                PipPoint(coordX: center - offset, coordY: center + offset),
                PipPoint(coordX: center + offset, coordY: center + offset)
            ]
        case 5:
            return [
                PipPoint(coordX: center - offset, coordY: center - offset),
                PipPoint(coordX: center + offset, coordY: center - offset),
                PipPoint(coordX: center, coordY: center),
                PipPoint(coordX: center - offset, coordY: center + offset),
                PipPoint(coordX: center + offset, coordY: center + offset)
            ]
        case 6:
            return [
                PipPoint(coordX: center - offset, coordY: center - offset),
                PipPoint(coordX: center + offset, coordY: center - offset),
                PipPoint(coordX: center - offset, coordY: center),
                PipPoint(coordX: center + offset, coordY: center),
                PipPoint(coordX: center - offset, coordY: center + offset),
                PipPoint(coordX: center + offset, coordY: center + offset)
            ]
        default:
            return []
        }
    }

    static func makeFaceMaterial(value: Int) -> SCNMaterial {
        let maps = generateFaceTextures(value: value, size: 512)
        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = maps.diffuse
        material.normal.contents = maps.normal
        material.normal.intensity = 1.15
        material.roughness.contents = maps.roughness
        material.metalness.contents = 0.0
        material.clearCoat.contents = 0.85
        material.clearCoatRoughness.contents = 0.08
        material.diffuse.mipFilter = .linear
        material.diffuse.maxAnisotropy = 8
        return material
    }

    static func generateFaceTextures(value: Int, size: Int) -> FaceMaps {
        let style = FaceStyle(
            pips: pipCenters(for: value),
            pipRadius: (value == 1) ? 0.118 : 0.086,
            rimWidth: 0.012,
            depthScale: (value == 1) ? 0.055 : 0.044,
            pipRed: (value == 1) ? 198.0 : 28.0,
            pipGreen: (value == 1) ? 36.0 : 30.0,
            pipBlue: (value == 1) ? 36.0 : 36.0
        )

        let pixelCount = size * size
        var diffuseBytes = [UInt8](repeating: 255, count: pixelCount * 4)
        var normalBytes = [UInt8](repeating: 255, count: pixelCount * 4)
        var roughnessBytes = [UInt8](repeating: 36, count: pixelCount)
        let invSize = 1.0 / Float(size)

        for row in 0..<size {
            let texV = (Float(row) + 0.5) * invSize
            for col in 0..<size {
                let texU = (Float(col) + 0.5) * invSize
                let sample = sampleFacePixel(texU: texU, texV: texV, style: style)

                let rgbaIndex = (row * size + col) * 4
                diffuseBytes[rgbaIndex] = clampByte(sample.red)
                diffuseBytes[rgbaIndex + 1] = clampByte(sample.green)
                diffuseBytes[rgbaIndex + 2] = clampByte(sample.blue)
                diffuseBytes[rgbaIndex + 3] = 255

                normalBytes[rgbaIndex] = clampByte((sample.normalX * 0.5 + 0.5) * 255.0)
                normalBytes[rgbaIndex + 1] = clampByte((sample.normalY * 0.5 + 0.5) * 255.0)
                normalBytes[rgbaIndex + 2] = clampByte((sample.normalZ * 0.5 + 0.5) * 255.0)
                normalBytes[rgbaIndex + 3] = 255

                roughnessBytes[row * size + col] = clampByte(sample.roughness * 255.0)
            }
        }

        return FaceMaps(
            diffuse: makeRGBAImage(bytes: diffuseBytes, width: size, height: size),
            normal: makeRGBAImage(bytes: normalBytes, width: size, height: size),
            roughness: makeGrayImage(bytes: roughnessBytes, width: size, height: size)
        )
    }

    fileprivate struct NearestPipHit {
        let distance: Float
        let deltaX: Float
        let deltaY: Float
    }

    static func sampleFacePixel(texU: Float, texV: Float, style: FaceStyle) -> PixelSample {
        let hit = nearestPip(texU: texU, texV: texV, pips: style.pips)
        let nearestDist = hit.distance
        let deltaX = hit.deltaX
        let deltaY = hit.deltaY
        let edgeDist = min(min(texU, 1.0 - texU), min(texV, 1.0 - texV))
        let edgeShade = 0.955 + 0.045 * smoothstep(0.0, 0.14, edgeDist)

        var red: Float = 249.0 * edgeShade
        var green: Float = 246.0 * edgeShade
        var blue: Float = 239.0 * edgeShade
        var normalX: Float = 0.0
        var normalY: Float = 0.0
        var normalZ: Float = 1.0
        var roughness: Float = 0.14

        let outerRadius = style.pipRadius + style.rimWidth
        if nearestDist < outerRadius {
            let paintMask = 1.0 - smoothstep(style.pipRadius - 0.004, style.pipRadius + 0.004, nearestDist)
            let bowlRatio = min(nearestDist / style.pipRadius, 1.0)
            let bowlAO = 0.72 + 0.28 * (bowlRatio * bowlRatio)

            red = red * (1.0 - paintMask) + (style.pipRed * bowlAO) * paintMask
            green = green * (1.0 - paintMask) + (style.pipGreen * bowlAO) * paintMask
            blue = blue * (1.0 - paintMask) + (style.pipBlue * bowlAO) * paintMask
            roughness = 0.14 * (1.0 - paintMask) + 0.44 * paintMask

            if nearestDist > 1e-5 {
                let slopeMag = dimpleSlope(
                    normalizedDist: nearestDist / outerRadius,
                    depthScale: style.depthScale,
                    outerRadius: outerRadius
                )
                normalX = -(deltaX / nearestDist) * slopeMag
                normalY = (deltaY / nearestDist) * slopeMag
                let invLen = 1.0 / sqrtf(normalX * normalX + normalY * normalY + 1.0)
                normalX *= invLen
                normalY *= invLen
                normalZ = invLen
            }
        }

        return PixelSample(
            red: red, green: green, blue: blue,
            normalX: normalX, normalY: normalY, normalZ: normalZ, roughness: roughness
        )
    }

    static func nearestPip(texU: Float, texV: Float, pips: [PipPoint]) -> NearestPipHit {
        var nearestDist: Float = 10.0
        var deltaX: Float = 0.0
        var deltaY: Float = 0.0
        for pip in pips {
            let diffX = texU - pip.coordX
            let diffY = texV - pip.coordY
            let dist = sqrtf(diffX * diffX + diffY * diffY)
            if dist < nearestDist {
                nearestDist = dist
                deltaX = diffX
                deltaY = diffY
            }
        }
        return NearestPipHit(distance: nearestDist, deltaX: deltaX, deltaY: deltaY)
    }

    static func dimpleSlope(normalizedDist: Float, depthScale: Float, outerRadius: Float) -> Float {
        if normalizedDist < 0.85 {
            let inner = normalizedDist / 0.85
            return (depthScale / outerRadius) * 2.2 * inner / sqrtf(max(0.18, 1.0 - 0.72 * inner * inner))
        }
        let rimProgress = (normalizedDist - 0.85) / 0.15
        let fade = 1.0 - smoothstep(0.0, 1.0, rimProgress)
        return (depthScale / outerRadius) * 2.2 * fade
    }

    static func makeStudioEnvironmentMap() -> CGImage {
        let width = 256
        let height = 128
        var bytes = [UInt8](repeating: 255, count: width * height * 4)

        for row in 0..<height {
            let texV = Float(row) / Float(height - 1)
            for col in 0..<width {
                let texU = Float(col) / Float(width - 1)
                let lum = studioLuminance(texU: texU, texV: texV)
                let idx = (row * width + col) * 4
                bytes[idx] = clampByte(lum * 255.0)
                bytes[idx + 1] = clampByte(lum * 252.0)
                bytes[idx + 2] = clampByte(lum * 246.0)
                bytes[idx + 3] = 255
            }
        }

        return makeRGBAImage(bytes: bytes, width: width, height: height)
    }

    static func studioLuminance(texU: Float, texV: Float) -> Float {
        var lum: Float
        if texV < 0.45 {
            lum = 0.92 - 0.35 * (texV / 0.45)
        } else if texV < 0.58 {
            lum = 0.57 - 0.25 * ((texV - 0.45) / 0.13)
        } else {
            lum = 0.32
        }

        let keyDist = hypotf((texU - 0.28) * 2.2, (texV - 0.20) * 3.0)
        if keyDist < 0.55 {
            let falloff = 1.0 - keyDist / 0.55
            lum += 0.35 * falloff * falloff
        }

        let fillDist = hypotf((texU - 0.76) * 2.0, (texV - 0.30) * 3.2)
        if fillDist < 0.45 {
            let falloff = 1.0 - fillDist / 0.45
            lum += 0.22 * falloff * falloff
        }

        return lum
    }

    static func smoothstep(_ edge0: Float, _ edge1: Float, _ value: Float) -> Float {
        let clamped = max(0.0, min(1.0, (value - edge0) / (edge1 - edge0)))
        return clamped * clamped * (3.0 - 2.0 * clamped)
    }

    static func clampByte(_ value: Float) -> UInt8 {
        UInt8(max(0, min(255, Int(value.rounded()))))
    }

    static func makeRGBAImage(bytes: [UInt8], width: Int, height: Int) -> CGImage {
        let data = Data(bytes)
        let provider = CGDataProvider(data: data as CFData)!
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )!
    }

    static func makeGrayImage(bytes: [UInt8], width: Int, height: Int) -> CGImage {
        let data = Data(bytes)
        let provider = CGDataProvider(data: data as CFData)!
        let colorSpace = CGColorSpaceCreateDeviceGray()
        return CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: width,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: true,
            intent: .defaultIntent
        )!
    }
}
