//
//  RollDiceView.swift
//  Random
//
//  Created by シン・ジャスティン on 3/9/23.
//

import SceneKit
import SwiftUI

struct RollDiceView: View {

    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var controller = DiceSceneController()
    @State private var lastDiceCount: Int = 1

    var body: some View {
        DiceSceneView(
            controller: controller,
            onFlick: { velocity in
                controller.roll(count: lastDiceCount, flickVelocity: velocity)
            },
            onShake: {
                controller.roll(count: lastDiceCount)
            }
        )
        .ignoresSafeArea()
        .safeAreaInset(edge: .top, spacing: 0) {
            ZStack {
                if !controller.rolledValues.isEmpty {
                    resultPill
                }
            }
            .padding(.top, 8)
            .animation(.spring(response: 0.35, dampingFraction: 0.82), value: controller.rolledValues)
            .allowsHitTesting(false)
        }
        .randomlyNavigation(title: "Do.DiceRoll.ViewTitle")
        .toolBottomSheet(
            text: "Do.DiceRoll.ViewTitle",
            icon: "die.face.5.fill",
            action: { rollDice(count: lastDiceCount) },
            copyHidden: true,
            config: {
                HStack(spacing: 8) {
                    ForEach(1...5, id: \.self) { count in
                        Button {
                            rollDice(count: count)
                        } label: {
                            Text("\(count)")
                                .font(.subheadline.weight(.semibold).monospacedDigit())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 8)
                                .background(
                                    lastDiceCount == count
                                        ? Color.accentColor.opacity(0.18)
                                        : Color.primary.opacity(0.06),
                                    in: Capsule()
                                )
                                .foregroundStyle(lastDiceCount == count ? Color.accentColor : Color.secondary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        )
        .onChange(of: colorScheme) { _, newValue in
            controller.updateAppearance(isDark: newValue == .dark)
        }
        .onAppear {
            controller.updateAppearance(isDark: colorScheme == .dark)
        }
        .toolbarColorScheme(colorScheme, for: .navigationBar)
    }

    private var resultPill: some View {
        Group {
            if controller.rolledValues.count == 1, let value = controller.rolledValues.first {
                Text("\(value)")
            } else {
                Text("Do.DiceRoll.Total.\(String(controller.total))")
            }
        }
        .font(.headline.weight(.bold).monospacedDigit())
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .glassEffect(.regular, in: .capsule)
        .transition(.scale(scale: 0.9).combined(with: .opacity))
    }

    private func rollDice(count: Int) {
        lastDiceCount = count
        controller.roll(count: count)
    }

}

private struct DiceSceneView: UIViewRepresentable {

    let controller: DiceSceneController
    let onFlick: (CGVector) -> Void
    let onShake: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onFlick: onFlick, onShake: onShake)
    }

    func makeUIView(context: Context) -> DiceSCNView {
        let view = DiceSCNView()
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

    func updateUIView(_ uiView: DiceSCNView, context: Context) {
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
            let speed = hypot(velocity.x, velocity.y)
            guard speed > 180 else { return }
            onFlick(CGVector(dx: velocity.x, dy: velocity.y))
        }
    }
}

private final class DiceSCNView: SCNView {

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
