//
//  TossCoinView.swift
//  Random
//
//  Created by シン・ジャスティン on 3/9/23.
//

import SceneKit
import SwiftUI

struct TossCoinView: View {

    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var controller = CoinSceneController()

    var body: some View {
        CoinSceneView(
            controller: controller,
            onFlick: { velocity in
                controller.flip(flickVelocity: velocity)
            },
            onShake: {
                controller.flip()
            }
        )
        .ignoresSafeArea()
        .safeAreaInset(edge: .top, spacing: 0) {
            ZStack {
                if let side = controller.landedSide {
                    resultPill(for: side)
                }
            }
            .padding(.top, 8)
            .animation(.spring(response: 0.35, dampingFraction: 0.82), value: controller.landedSide)
            .allowsHitTesting(false)
        }
        .toolBottomSheet(
            text: "Shared.Do.FlipCoin",
            icon: "hands.sparkles.fill",
            action: { controller.flip() },
            copyHidden: true,
            hapticOnAction: false
        )
        .onChange(of: colorScheme) { _, newValue in
            controller.updateAppearance(isDark: newValue == .dark)
        }
        .onAppear {
            controller.updateAppearance(isDark: colorScheme == .dark)
        }
        .toolbarColorScheme(colorScheme, for: .navigationBar)
        .randomlyNavigation(title: "Do.CoinFlip.ViewTitle")
    }

    private func resultPill(for side: CoinSceneController.CoinSide) -> some View {
        Text(side == .heads ? "Do.CoinFlip.Heads" : "Do.CoinFlip.Tails")
            .font(.headline.weight(.bold))
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .glassEffect(.regular, in: .capsule)
            .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

}

private struct CoinSceneView: UIViewRepresentable {

    let controller: CoinSceneController
    let onFlick: (CGVector) -> Void
    let onShake: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFlick: onFlick, onShake: onShake)
    }

    func makeUIView(context: Context) -> CoinSCNView {
        let view = CoinSCNView()
        view.scene = controller.scene
        view.pointOfView = controller.cameraNode
        view.delegate = controller
        view.preferredFramesPerSecond = 120
        view.antialiasingMode = .multisampling4X
        view.autoenablesDefaultLighting = false
        view.allowsCameraControl = false
        view.isPlaying = true
        view.backgroundColor = .clear
        view.onLayout = { size in
            controller.updateBounds(for: size)
        }
        view.onShake = {
            context.coordinator.onShake()
        }

        let pan = UIPanGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handlePan(_:))
        )
        view.addGestureRecognizer(pan)

        return view
    }

    func updateUIView(_ uiView: CoinSCNView, context: Context) {
        context.coordinator.onFlick = onFlick
        context.coordinator.onShake = onShake
    }

    final class Coordinator: NSObject {
        var onFlick: (CGVector) -> Void
        var onShake: () -> Void

        init(onFlick: @escaping (CGVector) -> Void, onShake: @escaping () -> Void) {
            self.onFlick = onFlick
            self.onShake = onShake
        }

        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            guard gesture.state == .ended, let view = gesture.view else { return }
            let velocity = gesture.velocity(in: view)
            guard hypot(velocity.x, velocity.y) > 180 else { return }
            onFlick(CGVector(dx: velocity.x, dy: velocity.y))
        }
    }
}

private final class CoinSCNView: SCNView {

    var onLayout: ((CGSize) -> Void)?
    var onShake: (() -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            becomeFirstResponder()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?(bounds.size)
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake?()
        } else {
            super.motionEnded(motion, with: event)
        }
    }
}
