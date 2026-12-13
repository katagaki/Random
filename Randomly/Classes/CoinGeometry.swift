import CoreGraphics
import SceneKit
import UIKit

enum CoinPhysicsCategory {
    static let coin = 1 << 0
    static let floor = 1 << 1
    static let wall = 1 << 2
}

enum CoinGeometry {

    static let radius: CGFloat = 1.35
    static let thickness: CGFloat = 0.22

    private static let cachedMaterials: [SCNMaterial] = [
        makeEdgeMaterial(),
        makeFaceMaterial(isHeads: true),
        makeFaceMaterial(isHeads: false)
    ]

    private static let cachedPhysicsShape: SCNPhysicsShape = {
        let cylinder = SCNCylinder(radius: radius, height: thickness)
        cylinder.radialSegmentCount = 32
        return SCNPhysicsShape(geometry: cylinder, options: nil)
    }()

    static func makeCoinNode() -> SCNNode {
        let cylinder = SCNCylinder(radius: radius, height: thickness)
        cylinder.radialSegmentCount = 96
        cylinder.materials = cachedMaterials

        let node = SCNNode(geometry: cylinder)
        node.name = "coin"
        node.castsShadow = true

        let body = SCNPhysicsBody(type: .dynamic, shape: cachedPhysicsShape)
        body.mass = 1.8
        body.restitution = 0.22
        body.friction = 0.62
        body.rollingFriction = 0.05
        body.damping = 0.05
        body.angularDamping = 0.08
        body.continuousCollisionDetectionThreshold = 0.15
        body.categoryBitMask = CoinPhysicsCategory.coin
        body.collisionBitMask = CoinPhysicsCategory.floor | CoinPhysicsCategory.wall
        body.contactTestBitMask = CoinPhysicsCategory.floor | CoinPhysicsCategory.wall
        node.physicsBody = body

        return node
    }

    private struct CoinFaceMaps {
        let diffuse: CGImage
        let normal: CGImage
        let roughness: CGImage
    }

    private static func makeEdgeMaterial() -> SCNMaterial {
        let width = 1024
        let height = 32
        let reedCount: Float = 103.0
        var diffuseBytes = [UInt8](repeating: 255, count: width * height * 4)
        var normalBytes = [UInt8](repeating: 255, count: width * height * 4)
        var roughBytes = [UInt8](repeating: 64, count: width * height)

        for col in 0..<width {
            let phase = (Float(col) / Float(width)) * reedCount * 2.0 * .pi
            let wave = 0.5 + 0.5 * cosf(phase)
            let slope = -sinf(phase) * 0.72
            let invLen = 1.0 / sqrtf(slope * slope + 1.0)
            let normX = clampByte((slope * invLen * 0.5 + 0.5) * 255.0)
            let normZ = clampByte((invLen * 0.5 + 0.5) * 255.0)
            let shade = 162.0 + 62.0 * wave
            let red = clampByte(shade * 0.98)
            let green = clampByte(shade * 0.99)
            let blue = clampByte(shade * 1.02)
            let rough = clampByte((0.40 - 0.22 * wave) * 255.0)

            for row in 0..<height {
                let idx = (row * width + col) * 4
                diffuseBytes[idx] = red
                diffuseBytes[idx + 1] = green
                diffuseBytes[idx + 2] = blue
                diffuseBytes[idx + 3] = 255
                normalBytes[idx] = normX
                normalBytes[idx + 1] = 128
                normalBytes[idx + 2] = normZ
                normalBytes[idx + 3] = 255
                roughBytes[row * width + col] = rough
            }
        }

        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = makeRGBAImage(bytes: diffuseBytes, width: width, height: height)
        material.normal.contents = makeRGBAImage(bytes: normalBytes, width: width, height: height)
        material.normal.intensity = 1.2
        material.roughness.contents = makeGrayImage(bytes: roughBytes, width: width, height: height)
        material.metalness.contents = 0.90
        return material
    }

    private static func makeFaceMaterial(isHeads: Bool) -> SCNMaterial {
        let size = 512
        var pixels = [UInt8](repeating: 0, count: size * size)
        let context = CGContext(
            data: &pixels,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: size,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        )!
        CoinArtwork.drawFaceHeight(in: context, size: size, isHeads: isHeads)
        let heights = softBlur(pixels.map { Float($0) / 255.0 }, size: size)
        let maps = buildPBRMaps(from: heights, size: size)

        let material = SCNMaterial()
        material.lightingModel = .physicallyBased
        material.diffuse.contents = maps.diffuse
        material.normal.contents = maps.normal
        material.normal.intensity = 1.4
        material.roughness.contents = maps.roughness
        material.metalness.contents = 0.88
        material.diffuse.mipFilter = .linear
        material.diffuse.maxAnisotropy = 8
        return material
    }

    private static func buildPBRMaps(from heights: [Float], size: Int) -> CoinFaceMaps {
        let count = size * size
        var diffuseBytes = [UInt8](repeating: 255, count: count * 4)
        var normalBytes = [UInt8](repeating: 255, count: count * 4)
        var roughBytes = [UInt8](repeating: 55, count: count)
        let centerCoord = Float(size) * 0.5

        for row in 0..<size {
            let rowUp = max(0, row - 1)
            let rowDown = min(size - 1, row + 1)
            for col in 0..<size {
                let colLeft = max(0, col - 1)
                let colRight = min(size - 1, col + 1)

                let heightVal = heights[row * size + col]
                let gradX = (heights[row * size + colRight] - heights[row * size + colLeft]) * 3.2
                let gradY = (heights[rowDown * size + col] - heights[rowUp * size + col]) * 3.2
                let invLen = 1.0 / sqrtf(gradX * gradX + gradY * gradY + 1.0)

                let angle = atan2f(Float(row) - centerCoord, Float(col) - centerCoord)
                let baseLum = 222.0 * (0.96 + 0.04 * cosf(angle * 2.0 + 0.6)) * (0.90 + 0.14 * heightVal)

                let idx = (row * size + col) * 4
                diffuseBytes[idx] = clampByte(baseLum * 0.99)
                diffuseBytes[idx + 1] = clampByte(baseLum * 0.995)
                diffuseBytes[idx + 2] = clampByte(baseLum * 1.015)
                diffuseBytes[idx + 3] = 255

                normalBytes[idx] = clampByte((-gradX * invLen * 0.5 + 0.5) * 255.0)
                normalBytes[idx + 1] = clampByte((gradY * invLen * 0.5 + 0.5) * 255.0)
                normalBytes[idx + 2] = clampByte((invLen * 0.5 + 0.5) * 255.0)
                normalBytes[idx + 3] = 255

                roughBytes[row * size + col] = clampByte((0.17 + 0.18 * heightVal) * 255.0)
            }
        }

        return CoinFaceMaps(
            diffuse: makeRGBAImage(bytes: diffuseBytes, width: size, height: size),
            normal: makeRGBAImage(bytes: normalBytes, width: size, height: size),
            roughness: makeGrayImage(bytes: roughBytes, width: size, height: size)
        )
    }

    private static func softBlur(_ src: [Float], size: Int) -> [Float] {
        var out = src
        for row in 1..<(size - 1) {
            for col in 1..<(size - 1) {
                let idx = row * size + col
                out[idx] = (src[idx] * 4.0 + src[idx - 1] + src[idx + 1] + src[idx - size] + src[idx + size]) * 0.125
            }
        }
        return out
    }

    private static func clampByte(_ value: Float) -> UInt8 {
        UInt8(max(0, min(255, Int(value.rounded()))))
    }

    private static func makeRGBAImage(bytes: [UInt8], width: Int, height: Int) -> CGImage {
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
            bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )!
    }

    private static func makeGrayImage(bytes: [UInt8], width: Int, height: Int) -> CGImage {
        let provider = CGDataProvider(data: Data(bytes) as CFData)!
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 8,
            bytesPerRow: width, space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider, decode: nil, shouldInterpolate: true, intent: .defaultIntent
        )!
    }
}
