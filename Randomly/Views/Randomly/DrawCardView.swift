//
//  DrawCardView.swift
//  Randomly
//
//  Created by シン・ジャスティン on 2024/02/12.
//

import SceneKit
import SwiftUI

struct DrawCardView: View {

    @Environment(\.colorScheme) private var colorScheme
    @StateObject private var controller = CardSceneController()
    @State var cardsInDeck: [PlayingCard] = []
    @State var cardsDrawn: [PlayingCard] = []
    @State var numberOfCardsToDraw: Float = 1.0
    @State private var drawDebounceTask: Task<Void, Never>?
    @State private var history: [ResultHistoryItem] = []

    var body: some View {
        CardSceneView(controller: controller)
            .ignoresSafeArea()
            .safeAreaInset(edge: .bottom) {
                VStack(alignment: .leading, spacing: 8.0) {
                    Text("Do.CardDraw.NumberToDraw.\(String(Int(numberOfCardsToDraw)))")
                    Slider(value: $numberOfCardsToDraw, in: 1...6, step: 1)
                }
                .bottomBarBackground()
            }
            .task {
                drawCards()
            }
            .onChange(of: numberOfCardsToDraw) {
                scheduleDebouncedDraw()
            }
            .onChange(of: colorScheme) { _, newValue in
                controller.updateAppearance(isDark: newValue == .dark)
            }
            .onAppear {
                controller.updateAppearance(isDark: colorScheme == .dark)
            }
            .toolbarColorScheme(colorScheme, for: .navigationBar)
            .randomlyNavigation(title: "Do.CardDraw.ViewTitle")
            .resultHistory($history)
            .toolbar {
                ToolbarItem(placement: .bottomBar) {
                    CopyToolbarButton(disabled: cardsDrawn.isEmpty) {
                        copyCardNames()
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Shared.Draw", systemImage: "sparkles") {
                        drawCards()
                    }
                    .buttonStyle(.glassProminent)
                }
            }
    }

    private func copyCardNames() {
        let cardNames: String = cardsDrawn.reduce(into: "", { partialResult, card in
            partialResult += card.name() + "\n"
        })
        UIPasteboard.general.string = cardNames.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func scheduleDebouncedDraw() {
        drawDebounceTask?.cancel()
        drawDebounceTask = Task {
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            drawCards()
        }
    }

    func drawCards() {
        drawDebounceTask?.cancel()
        resetDeck()
        for _ in 0..<Int(numberOfCardsToDraw) {
            cardsDrawn.append(cardsInDeck.remove(at: (0..<cardsInDeck.count).randomElement()!))
        }
        let drawnNames = cardsDrawn.map { $0.name() }
        history.record(drawnNames.joined(separator: "\n"), displayText: drawnNames.joined(separator: ", "))
        controller.deal(cards: cardsDrawn)
    }

    func resetDeck() {
        let cardTypes: [PlayingCardType] = [.club, .diamond, .heart, .spade]
        let cardNumbers: [Int] = Array(1...13)
        cardsDrawn.removeAll()
        cardsInDeck.removeAll()
        for cardType in cardTypes {
            for cardNumber in cardNumbers {
                cardsInDeck.append(PlayingCard(type: cardType, number: cardNumber))
            }
        }
        cardsInDeck.shuffle()
    }
}

private struct CardSceneView: UIViewRepresentable {

    let controller: CardSceneController

    func makeCoordinator() -> Coordinator {
        Coordinator(controller: controller)
    }

    func makeUIView(context: Context) -> CardSCNView {
        let view = CardSCNView()
        view.scene = controller.scene
        view.pointOfView = controller.cameraNode
        view.preferredFramesPerSecond = 120
        view.antialiasingMode = .multisampling4X
        view.autoenablesDefaultLighting = false
        view.allowsCameraControl = false
        view.isPlaying = true
        view.backgroundColor = .clear
        view.onLayout = { size in
            controller.updateViewport(size: size)
        }

        let tap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )
        view.addGestureRecognizer(tap)

        return view
    }

    func updateUIView(_ uiView: CardSCNView, context: Context) { }

    final class Coordinator: NSObject {
        let controller: CardSceneController

        init(controller: CardSceneController) {
            self.controller = controller
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView else { return }
            controller.handleTap(at: gesture.location(in: view), in: view)
        }
    }
}

private final class CardSCNView: SCNView {

    var onLayout: ((CGSize) -> Void)?

    override func layoutSubviews() {
        super.layoutSubviews()
        onLayout?(bounds.size)
    }
}
